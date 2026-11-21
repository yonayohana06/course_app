import 'package:course_app/core/error/failure.dart';
import 'package:course_app/core/network/api_client.dart';
import 'package:course_app/core/network/api_endpoints.dart';
import 'package:course_app/features/course/data/datasources/remote_course_data_source.dart';
import 'package:course_app/features/course/data/repositories/course_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApiClient extends Mock implements ApiClient {}

void main() {
  late MockApiClient mockApiClient;
  late RemoteCourseDataSource dataSource;
  final testRequestOptions = RequestOptions(path: ApiEndpoints.courses);

  setUp(() {
    mockApiClient = MockApiClient();
    dataSource = RemoteCourseDataSource(apiClient: mockApiClient);
  });

  group('RemoteCourseDataSource Unit Tests with Mocktail', () {
    test('getCourses returns parsed CourseModel list on successful HTTP response',
        () async {
      // Arrange
      final responseData = {
        'status': 'success',
        'data': [
          {
            'id': 'c1',
            'title': 'Flutter Remote Architecture',
            'tagline': 'Modern patterns with Dio & Riverpod',
            'description': 'Full course on Clean Architecture',
            'instructor': {
              'name': 'Alex',
              'role': 'Lead Mobile Architect',
              'avatarUrl': 'https://example.com/alex.png',
            },
            'thumbnailUrl': 'https://example.com/thumb.png',
            'category': 'Mobile Development',
            'level': 'Advanced',
            'totalDuration': '1h 30m',
            'rating': 4.9,
            'lessonsCount': 1,
            'lessons': [
              {
                'id': 'l1',
                'courseId': 'c1',
                'order': 1,
                'title': 'Introduction',
                'duration': '10:00',
                'durationSeconds': 600,
                'videoUrl': 'https://example.com/intro.mp4',
                'summary': 'Intro to Remote Architecture',
              }
            ],
          }
        ]
      };

      when(() => mockApiClient.get<Map<String, dynamic>>(ApiEndpoints.courses))
          .thenAnswer(
        (_) async => Response(
          requestOptions: testRequestOptions,
          statusCode: 200,
          data: responseData,
        ),
      );

      // Act
      final result = await dataSource.getCourses();

      // Assert
      expect(result.length, equals(1));
      expect(result.first.id, equals('c1'));
      expect(result.first.title, equals('Flutter Remote Architecture'));
      expect(result.first.lessons.length, equals(1));
      expect(result.first.lessons.first.id, equals('l1'));
      verify(() => mockApiClient.get<Map<String, dynamic>>(ApiEndpoints.courses))
          .called(1);
    });

    test('getCourses propagates Failure when ApiClient throws Failure', () async {
      // Arrange
      when(() => mockApiClient.get<Map<String, dynamic>>(ApiEndpoints.courses))
          .thenThrow(const ServerFailure('Internal Server Error', statusCode: 500));

      // Act & Assert
      expect(
        () => dataSource.getCourses(),
        throwsA(isA<ServerFailure>()),
      );
      verify(() => mockApiClient.get<Map<String, dynamic>>(ApiEndpoints.courses))
          .called(1);
    });

    test('remoteCourseDataSourceProvider provides RemoteCourseDataSource instance',
        () {
      // Arrange
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Act
      final ds = container.read(remoteCourseDataSourceProvider);

      // Assert
      expect(ds, isA<RemoteCourseDataSource>());
      expect(ds.apiClient, isNotNull);
    });
  });
}
