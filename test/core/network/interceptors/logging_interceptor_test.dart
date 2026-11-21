import 'package:course_app/core/network/interceptors/logging_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler {}

class MockResponseInterceptorHandler extends Mock
    implements ResponseInterceptorHandler {}

class MockErrorInterceptorHandler extends Mock
    implements ErrorInterceptorHandler {}

void main() {
  group('LoggingInterceptor Tests with Mocktail', () {
    late MockRequestInterceptorHandler mockRequestHandler;
    late MockResponseInterceptorHandler mockResponseHandler;
    late MockErrorInterceptorHandler mockErrorHandler;
    late List<String> logs;

    setUp(() {
      mockRequestHandler = MockRequestInterceptorHandler();
      mockResponseHandler = MockResponseInterceptorHandler();
      mockErrorHandler = MockErrorInterceptorHandler();
      logs = [];
    });

    test('logs request details when enabled', () {
      // Arrange
      final interceptor = LoggingInterceptor(
        isEnabled: true,
        logPrint: (msg) => logs.add(msg),
      );
      final options = RequestOptions(
        path: '/courses',
        method: 'POST',
        headers: {'Authorization': 'Bearer 123'},
        queryParameters: {'limit': 10},
        data: {'title': 'Flutter Deep Dive'},
      );

      // Act
      interceptor.onRequest(options, mockRequestHandler);

      // Assert
      expect(logs.any((msg) => msg.contains('[HTTP REQUEST] POST')), isTrue);
      expect(logs.any((msg) => msg.contains('Headers:')), isTrue);
      expect(logs.any((msg) => msg.contains('Query:')), isTrue);
      expect(logs.any((msg) => msg.contains('Body:')), isTrue);
      verify(() => mockRequestHandler.next(options)).called(1);
    });

    test('logs response details when enabled', () {
      // Arrange
      final interceptor = LoggingInterceptor(
        isEnabled: true,
        logPrint: (msg) => logs.add(msg),
      );
      final options = RequestOptions(path: '/courses', method: 'GET');
      final response = Response(
        requestOptions: options,
        statusCode: 200,
        data: {'status': 'success'},
      );

      // Act
      interceptor.onResponse(response, mockResponseHandler);

      // Assert
      expect(logs.any((msg) => msg.contains('[HTTP RESPONSE] 200 GET')), isTrue);
      expect(logs.any((msg) => msg.contains('Data: {status: success}')), isTrue);
      verify(() => mockResponseHandler.next(response)).called(1);
    });

    test('logs error details when enabled', () {
      // Arrange
      final interceptor = LoggingInterceptor(
        isEnabled: true,
        logPrint: (msg) => logs.add(msg),
      );
      final options = RequestOptions(path: '/courses', method: 'GET');
      final error = DioException(
        requestOptions: options,
        type: DioExceptionType.connectionTimeout,
        message: 'Timeout occurred',
        response: Response(
          requestOptions: options,
          statusCode: 408,
          data: 'Gateway Timeout',
        ),
      );

      // Act
      interceptor.onError(error, mockErrorHandler);

      // Assert
      expect(logs.any((msg) => msg.contains('[HTTP ERROR] 408 GET')), isTrue);
      expect(logs.any((msg) => msg.contains('Timeout occurred')), isTrue);
      verify(() => mockErrorHandler.next(error)).called(1);
    });

    test('prints nothing when isEnabled is false', () {
      // Arrange
      final interceptor = LoggingInterceptor(
        isEnabled: false,
        logPrint: (msg) => logs.add(msg),
      );
      final options = RequestOptions(path: '/courses');

      // Act
      interceptor.onRequest(options, mockRequestHandler);

      // Assert
      expect(logs.isEmpty, isTrue);
      verify(() => mockRequestHandler.next(options)).called(1);
    });
  });
}
