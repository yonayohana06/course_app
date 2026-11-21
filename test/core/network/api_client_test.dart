import 'package:course_app/core/error/failure.dart';
import 'package:course_app/core/network/api_client.dart';
import 'package:course_app/core/network/api_endpoints.dart';
import 'package:course_app/core/network/interceptors/auth_interceptor.dart';
import 'package:course_app/core/network/interceptors/logging_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late ApiClient apiClient;
  final testRequestOptions = RequestOptions(path: '/courses');

  setUp(() {
    mockDio = MockDio();
    apiClient = ApiClient(mockDio);
  });

  group('ApiClient Methods with Mocktail', () {
    test('get returns Response on success', () async {
      // Arrange
      final expectedResponse = Response<Map<String, dynamic>>(
        requestOptions: testRequestOptions,
        statusCode: 200,
        data: {'status': 'ok'},
      );
      when(() => mockDio.get<Map<String, dynamic>>(
            any(),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
          )).thenAnswer((_) async => expectedResponse);

      // Act
      final result = await apiClient.get<Map<String, dynamic>>('/courses');

      // Assert
      expect(result.data, equals({'status': 'ok'}));
      expect(result.statusCode, equals(200));
      verify(() => mockDio.get<Map<String, dynamic>>('/courses')).called(1);
    });

    test('get throws mapped Failure when Dio throws DioException', () async {
      // Arrange
      when(() => mockDio.get<dynamic>(
            any(),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
          )).thenThrow(
        DioException(
          requestOptions: testRequestOptions,
          type: DioExceptionType.connectionTimeout,
        ),
      );

      // Act & Assert
      expect(
        () => apiClient.get<dynamic>('/courses'),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('post returns Response on success', () async {
      // Arrange
      final expectedResponse = Response<Map<String, dynamic>>(
        requestOptions: testRequestOptions,
        statusCode: 201,
        data: {'id': '101'},
      );
      when(() => mockDio.post<Map<String, dynamic>>(
            any(),
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
            onSendProgress: any(named: 'onSendProgress'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
          )).thenAnswer((_) async => expectedResponse);

      // Act
      final result = await apiClient.post<Map<String, dynamic>>(
        '/courses',
        data: {'title': 'New Course'},
      );

      // Assert
      expect(result.data, equals({'id': '101'}));
      expect(result.statusCode, equals(201));
    });

    test('post throws Failure on badResponse', () async {
      // Arrange
      when(() => mockDio.post<dynamic>(
            any(),
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
            onSendProgress: any(named: 'onSendProgress'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
          )).thenThrow(
        DioException(
          requestOptions: testRequestOptions,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: testRequestOptions,
            statusCode: 400,
            data: {'message': 'Data invalid'},
          ),
        ),
      );

      // Act & Assert
      expect(
        () => apiClient.post<dynamic>('/courses', data: {}),
        throwsA(isA<BadRequestFailure>()),
      );
    });

    test('put returns Response on success and throws Failure on error',
        () async {
      // Arrange
      final expectedResponse = Response<dynamic>(
        requestOptions: testRequestOptions,
        statusCode: 200,
      );
      when(() => mockDio.put<dynamic>(
            any(),
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
            onSendProgress: any(named: 'onSendProgress'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
          )).thenAnswer((_) async => expectedResponse);

      // Act
      final result = await apiClient.put<dynamic>('/courses/1', data: {});

      // Assert
      expect(result.statusCode, equals(200));

      // Error case
      when(() => mockDio.put<dynamic>(
            any(),
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
            onSendProgress: any(named: 'onSendProgress'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
          )).thenThrow(
        DioException(
          requestOptions: testRequestOptions,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: testRequestOptions,
            statusCode: 404,
          ),
        ),
      );

      expect(
        () => apiClient.put<dynamic>('/courses/1', data: {}),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('patch returns Response on success and throws Failure on error',
        () async {
      // Arrange
      final expectedResponse = Response<dynamic>(
        requestOptions: testRequestOptions,
        statusCode: 200,
      );
      when(() => mockDio.patch<dynamic>(
            any(),
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
            onSendProgress: any(named: 'onSendProgress'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
          )).thenAnswer((_) async => expectedResponse);

      // Act
      final result = await apiClient.patch<dynamic>('/courses/1', data: {});

      // Assert
      expect(result.statusCode, equals(200));

      // Error case
      when(() => mockDio.patch<dynamic>(
            any(),
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
            onSendProgress: any(named: 'onSendProgress'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
          )).thenThrow(
        DioException(
          requestOptions: testRequestOptions,
          type: DioExceptionType.cancel,
        ),
      );

      expect(
        () => apiClient.patch<dynamic>('/courses/1', data: {}),
        throwsA(isA<RequestCancelledFailure>()),
      );
    });

    test('delete returns Response on success and throws Failure on error',
        () async {
      // Arrange
      final expectedResponse = Response<dynamic>(
        requestOptions: testRequestOptions,
        statusCode: 204,
      );
      when(() => mockDio.delete<dynamic>(
            any(),
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
          )).thenAnswer((_) async => expectedResponse);

      // Act
      final result = await apiClient.delete<dynamic>('/courses/1');

      // Assert
      expect(result.statusCode, equals(204));

      // Error case
      when(() => mockDio.delete<dynamic>(
            any(),
            data: any(named: 'data'),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
          )).thenThrow(
        DioException(
          requestOptions: testRequestOptions,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: testRequestOptions,
            statusCode: 500,
          ),
        ),
      );

      expect(
        () => apiClient.delete<dynamic>('/courses/1'),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('download returns Response on success and throws Failure on error',
        () async {
      // Arrange
      final expectedResponse = Response<dynamic>(
        requestOptions: testRequestOptions,
        statusCode: 200,
      );
      when(() => mockDio.download(
            any(),
            any(),
            onReceiveProgress: any(named: 'onReceiveProgress'),
            queryParameters: any(named: 'queryParameters'),
            cancelToken: any(named: 'cancelToken'),
            deleteOnError: any(named: 'deleteOnError'),
            lengthHeader: any(named: 'lengthHeader'),
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => expectedResponse);

      // Act
      final result =
          await apiClient.download('https://video.mp4', '/path/save.mp4');

      // Assert
      expect(result.statusCode, equals(200));

      // Error case
      when(() => mockDio.download(
            any(),
            any(),
            onReceiveProgress: any(named: 'onReceiveProgress'),
            queryParameters: any(named: 'queryParameters'),
            cancelToken: any(named: 'cancelToken'),
            deleteOnError: any(named: 'deleteOnError'),
            lengthHeader: any(named: 'lengthHeader'),
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenThrow(
        DioException(
          requestOptions: testRequestOptions,
          type: DioExceptionType.connectionError,
        ),
      );

      expect(
        () => apiClient.download('https://video.mp4', '/path/save.mp4'),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });

  group('Riverpod Providers Tests', () {
    test('dioProvider configures BaseOptions and adds Interceptors', () {
      // Arrange
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Act
      final dio = container.read(dioProvider);

      // Assert
      expect(dio.options.baseUrl, equals(ApiEndpoints.defaultBaseUrl));
      expect(dio.options.connectTimeout, equals(ApiEndpoints.connectTimeout));
      expect(dio.options.receiveTimeout, equals(ApiEndpoints.receiveTimeout));
      expect(dio.options.sendTimeout, equals(ApiEndpoints.sendTimeout));
      expect(
        dio.interceptors.any((element) => element is AuthInterceptor),
        isTrue,
      );
      expect(
        dio.interceptors.any((element) => element is LoggingInterceptor),
        isTrue,
      );
    });

    test('apiClientProvider provides ApiClient instance', () {
      // Arrange
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Act
      final client = container.read(apiClientProvider);

      // Assert
      expect(client, isA<ApiClient>());
      expect(client.dio, isNotNull);
    });
  });
}
