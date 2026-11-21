import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Formatted HTTP logging interceptor for development and debugging.
///
/// Only prints logs when [isEnabled] is true (defaults to [kDebugMode]).
class LoggingInterceptor extends Interceptor {
  final bool isEnabled;
  final void Function(String message)? logPrint;

  LoggingInterceptor({
    this.isEnabled = kDebugMode,
    this.logPrint,
  });

  void _print(String message) {
    if (!isEnabled) return;
    if (logPrint != null) {
      logPrint!(message);
    } else {
      debugPrint(message);
    }
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (isEnabled) {
      _print('╭── [HTTP REQUEST] ${options.method.toUpperCase()} ${options.uri}');
      if (options.headers.isNotEmpty) {
        _print('│ Headers: ${options.headers}');
      }
      if (options.queryParameters.isNotEmpty) {
        _print('│ Query: ${options.queryParameters}');
      }
      if (options.data != null) {
        _print('│ Body: ${options.data}');
      }
      _print('╰──────────────────────────────────────────');
    }
    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (isEnabled) {
      final statusCode = response.statusCode ?? 0;
      final uri = response.requestOptions.uri;
      _print('╭── [HTTP RESPONSE] $statusCode ${response.requestOptions.method} $uri');
      _print('│ Data: ${response.data}');
      _print('╰──────────────────────────────────────────');
    }
    return handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (isEnabled) {
      final statusCode = err.response?.statusCode ?? 0;
      final uri = err.requestOptions.uri;
      _print('╭── [HTTP ERROR] $statusCode ${err.requestOptions.method} $uri');
      _print('│ Type: ${err.type}');
      _print('│ Message: ${err.message}');
      if (err.response?.data != null) {
        _print('│ Response Data: ${err.response?.data}');
      }
      _print('╰──────────────────────────────────────────');
    }
    return handler.next(err);
  }
}
