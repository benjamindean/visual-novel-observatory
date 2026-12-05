import 'dart:convert';

import 'package:dio/dio.dart';

import 'vndb_read_cache.dart';

class VndbCacheInterceptor extends Interceptor {
  VndbCacheInterceptor({this.cache, this.onConnectionFailure});

  final VndbReadCache? cache;
  final void Function()? onConnectionFailure;

  static const cacheKeyOption = 'vndbCacheKey';
  static const refreshOption = 'vndbRefresh';
  static const _maxAge = Duration(minutes: 15);
  static const _publicQueries = {
    '/vn',
    '/release',
    '/character',
    '/staff',
    '/producer',
    '/tag',
    '/trait',
    '/quote',
  };

  String? _key(RequestOptions options) {
    if (cache == null ||
        options.method != 'POST' ||
        !_publicQueries.contains(options.path)) {
      return null;
    }

    return options.extra[cacheKeyOption] as String? ??
        '${options.path}:${jsonEncode(options.data)}';
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final key = _key(options);
    final entry = key == null ? null : cache?.read(key);
    final now = DateTime.now().millisecondsSinceEpoch;

    if (entry != null &&
        options.extra[refreshOption] != true &&
        now - entry.savedAt < _maxAge.inMilliseconds) {
      handler.resolve(
        Response(requestOptions: options, data: entry.data, statusCode: 200),
      );
      return;
    }

    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final key = _key(response.requestOptions);
    final data = response.data;

    if (key != null &&
        response.statusCode == 200 &&
        data is Map<String, dynamic>) {
      await cache?.put(key, data);
    }

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (isVndbConnectionError(err)) {
      onConnectionFailure?.call();

      final key = _key(err.requestOptions);
      final cached = key == null ? null : cache?.read(key);

      if (cached != null) {
        handler.resolve(
          Response(
            requestOptions: err.requestOptions,
            data: cached.data,
            statusCode: 200,
          ),
        );
        return;
      }
    }

    handler.next(err);
  }
}

bool isVndbConnectionError(DioException error) => switch (error.type) {
  DioExceptionType.connectionError ||
  DioExceptionType.connectionTimeout ||
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout => true,
  DioExceptionType.unknown => error.error.toString().contains(
    'SocketException',
  ),
  _ => false,
};
