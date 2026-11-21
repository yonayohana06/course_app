import 'dart:async';

import 'package:dio/dio.dart';

/// Interceptor that attaches bearer authentication tokens to outgoing requests
/// and handles 401 Unauthorized responses.
class AuthInterceptor extends Interceptor {
  final FutureOr<String?> Function()? tokenProvider;
  final void Function()? onUnauthorized;

  AuthInterceptor({
    this.tokenProvider,
    this.onUnauthorized,
  });

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (tokenProvider != null) {
      final token = await tokenProvider!();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      onUnauthorized?.call();
    }
    return handler.next(err);
  }
}
