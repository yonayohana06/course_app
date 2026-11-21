import 'dart:io';

import 'package:course_app/core/error/failure.dart';
import 'package:course_app/core/network/error/error_handler.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ErrorHandler Unit Tests', () {
    final testRequestOptions = RequestOptions(path: '/test');

    test('returns original failure if already a Failure', () {
      // Arrange
      const original = NetworkFailure('Custom error');

      // Act
      final result = ErrorHandler.handle(original);

      // Assert
      expect(result, equals(original));
    });

    test('maps connection timeout to NetworkFailure', () {
      // Arrange
      final dioError = DioException(
        requestOptions: testRequestOptions,
        type: DioExceptionType.connectionTimeout,
      );

      // Act
      final result = ErrorHandler.handle(dioError);

      // Assert
      expect(result, isA<NetworkFailure>());
      expect(result.message, contains('Waktu koneksi habis'));
    });

    test('maps send and receive timeout to NetworkFailure', () {
      // Arrange
      final sendTimeoutError = DioException(
        requestOptions: testRequestOptions,
        type: DioExceptionType.sendTimeout,
      );
      final receiveTimeoutError = DioException(
        requestOptions: testRequestOptions,
        type: DioExceptionType.receiveTimeout,
      );

      // Act & Assert
      expect(ErrorHandler.handle(sendTimeoutError), isA<NetworkFailure>());
      expect(ErrorHandler.handle(receiveTimeoutError), isA<NetworkFailure>());
    });

    test('maps connectionError to NetworkFailure', () {
      // Arrange
      final dioError = DioException(
        requestOptions: testRequestOptions,
        type: DioExceptionType.connectionError,
      );

      // Act
      final result = ErrorHandler.handle(dioError);

      // Assert
      expect(result, isA<NetworkFailure>());
      expect(result.message, contains('Gagal terhubung ke server'));
    });

    test('maps badCertificate to NetworkFailure', () {
      // Arrange
      final dioError = DioException(
        requestOptions: testRequestOptions,
        type: DioExceptionType.badCertificate,
      );

      // Act
      final result = ErrorHandler.handle(dioError);

      // Assert
      expect(result, isA<NetworkFailure>());
      expect(result.message, contains('Sertifikat keamanan'));
    });

    test('maps cancel to RequestCancelledFailure', () {
      // Arrange
      final dioError = DioException(
        requestOptions: testRequestOptions,
        type: DioExceptionType.cancel,
      );

      // Act
      final result = ErrorHandler.handle(dioError);

      // Assert
      expect(result, isA<RequestCancelledFailure>());
      expect(result.message, contains('dibatalkan'));
    });

    test('maps 400 bad response to BadRequestFailure with custom message', () {
      // Arrange
      final dioError = DioException(
        requestOptions: testRequestOptions,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: testRequestOptions,
          statusCode: 400,
          data: {'message': 'Email tidak valid'},
        ),
      );

      // Act
      final result = ErrorHandler.handle(dioError);

      // Assert
      expect(result, isA<BadRequestFailure>());
      expect(result.message, equals('Email tidak valid'));
      expect(result.statusCode, equals(400));
    });

    test('maps 401/403 bad response to UnauthorizedFailure', () {
      // Arrange
      final dioError = DioException(
        requestOptions: testRequestOptions,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: testRequestOptions,
          statusCode: 401,
          data: {'error': 'Token kedaluwarsa'},
        ),
      );

      // Act
      final result = ErrorHandler.handle(dioError);

      // Assert
      expect(result, isA<UnauthorizedFailure>());
      expect(result.message, equals('Token kedaluwarsa'));
      expect(result.statusCode, equals(401));
    });

    test('maps 404 bad response to NotFoundFailure with fallback message', () {
      // Arrange
      final dioError = DioException(
        requestOptions: testRequestOptions,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: testRequestOptions,
          statusCode: 404,
          data: null,
        ),
      );

      // Act
      final result = ErrorHandler.handle(dioError);

      // Assert
      expect(result, isA<NotFoundFailure>());
      expect(result.message, contains('tidak ditemukan'));
      expect(result.statusCode, equals(404));
    });

    test('maps 500 server error to ServerFailure with custom detail', () {
      // Arrange
      final dioError = DioException(
        requestOptions: testRequestOptions,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: testRequestOptions,
          statusCode: 500,
          data: {'detail': 'Database failure'},
        ),
      );

      // Act
      final result = ErrorHandler.handle(dioError);

      // Assert
      expect(result, isA<ServerFailure>());
      expect(result.message, equals('Database failure'));
      expect(result.statusCode, equals(500));
    });

    test('maps string body message on badResponse', () {
      // Arrange
      final dioError = DioException(
        requestOptions: testRequestOptions,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: testRequestOptions,
          statusCode: 503,
          data: 'Service Unavailable',
        ),
      );

      // Act
      final result = ErrorHandler.handle(dioError);

      // Assert
      expect(result, isA<ServerFailure>());
      expect(result.message, equals('Service Unavailable'));
    });

    test('maps SocketException to NetworkFailure', () {
      // Arrange
      const socketException = SocketException('Failed host lookup');

      // Act
      final result = ErrorHandler.handle(socketException);

      // Assert
      expect(result, isA<NetworkFailure>());
    });

    test('maps FormatException to ServerFailure', () {
      // Arrange
      const formatException = FormatException('Invalid JSON');

      // Act
      final result = ErrorHandler.handle(formatException);

      // Assert
      expect(result, isA<ServerFailure>());
      expect(result.message, contains('Format respon data'));
    });

    test('maps generic Exception to UnexpectedFailure', () {
      // Arrange
      final genericException = Exception('Something bad happened');

      // Act
      final result = ErrorHandler.handle(genericException);

      // Assert
      expect(result, isA<UnexpectedFailure>());
      expect(result.message, contains('Something bad happened'));
    });
  });
}
