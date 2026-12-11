import 'dart:convert';

import 'package:dio/dio.dart';

import 'vndb_read_cache.dart';

class VndbCacheInterceptor extends Interceptor {
  VndbCacheInterceptor({
    this.cache,
    this.onConnectionFailure,
    this.onNetworkResponse,
  });

  final VndbReadCache? cache;
  final void Function()? onConnectionFailure;
  final void Function()? onNetworkResponse;

  static const cacheKeyOption = 'vndbCacheKey';
  static const refreshOption = 'vndbRefresh';
  static const offlineFallback = 'vndbOfflineFallback';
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
        options.headers.containsKey('Authorization') ||
        !_publicQueries.contains(options.path)) {
      return null;
    }

    return options.extra[cacheKeyOption] as String? ??
        '${options.path}:${jsonEncode(options.data)}';
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra[refreshOption] == true) {
      handler.next(options);
      return;
    }

    final key = _key(options);
    final entry = key == null ? null : cache?.read(key, maxAge: _maxAge);

    if (entry != null) {
      handler.resolve(
        Response(requestOptions: options, data: entry, statusCode: 200),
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
    onNetworkResponse?.call();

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
            data: cached,
            statusCode: 200,
            extra: {offlineFallback: true},
          ),
        );
        return;
      }
    } else if (err.response != null) {
      onNetworkResponse?.call();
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
