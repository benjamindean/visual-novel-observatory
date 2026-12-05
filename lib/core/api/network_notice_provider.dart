import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/error_utils.dart';

class NetworkNoticeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void reportFailure() => state = true;

  void reportResponse() => state = false;
}

final networkNoticeProvider = NotifierProvider<NetworkNoticeNotifier, bool>(
  NetworkNoticeNotifier.new,
);

Duration? retryVndbProvider(int retryCount, Object error) {
  if (isConnectionFailure(error)) {
    return null;
  }

  if (error is DioException) {
    final status = error.response?.statusCode;

    if (error.type == DioExceptionType.cancel ||
        (status != null && status >= 400 && status < 500)) {
      return null;
    }
  }

  return ProviderContainer.defaultRetry(retryCount, error);
}
