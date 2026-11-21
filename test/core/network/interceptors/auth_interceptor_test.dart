import 'package:course_app/core/network/interceptors/auth_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler {}

class MockErrorInterceptorHandler extends Mock
    implements ErrorInterceptorHandler {}

void main() {
  group('AuthInterceptor Tests with Mocktail', () {
    late MockRequestInterceptorHandler mockRequestHandler;
    late MockErrorInterceptorHandler mockErrorHandler;

    setUp(() {
      mockRequestHandler = MockRequestInterceptorHandler();
      mockErrorHandler = MockErrorInterceptorHandler();
    });

    test('injects Bearer token into Authorization header when token exists',
        () async {
      // Arrange
      final interceptor = AuthInterceptor(
        tokenProvider: () => 'valid-jwt-token-123',
      );
      final options = RequestOptions(path: '/courses');

      // Act
      await interceptor.onRequest(options, mockRequestHandler);

      // Assert
      expect(
        options.headers['Authorization'],
        equals('Bearer valid-jwt-token-123'),
      );
      verify(() => mockRequestHandler.next(options)).called(1);
    });

    test('does not modify Authorization header when token is null or empty',
        () async {
      // Arrange
      final interceptor = AuthInterceptor(
        tokenProvider: () => null,
      );
      final options = RequestOptions(path: '/courses');

      // Act
      await interceptor.onRequest(options, mockRequestHandler);

      // Assert
      expect(options.headers.containsKey('Authorization'), isFalse);
      verify(() => mockRequestHandler.next(options)).called(1);
    });

    test('calls onUnauthorized callback when response status code is 401', () {
      // Arrange
      bool onUnauthorizedCalled = false;
      final interceptor = AuthInterceptor(
        onUnauthorized: () {
          onUnauthorizedCalled = true;
        },
      );
      final options = RequestOptions(path: '/user');
      final dioException = DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: 401,
        ),
      );

      // Act
      interceptor.onError(dioException, mockErrorHandler);

      // Assert
      expect(onUnauthorizedCalled, isTrue);
      verify(() => mockErrorHandler.next(dioException)).called(1);
    });

    test('does not trigger onUnauthorized when status code is not 401', () {
      // Arrange
      bool onUnauthorizedCalled = false;
      final interceptor = AuthInterceptor(
        onUnauthorized: () {
          onUnauthorizedCalled = true;
        },
      );
      final options = RequestOptions(path: '/user');
      final dioException = DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: 404,
        ),
      );

      // Act
      interceptor.onError(dioException, mockErrorHandler);

      // Assert
      expect(onUnauthorizedCalled, isFalse);
      verify(() => mockErrorHandler.next(dioException)).called(1);
    });
  });
}
