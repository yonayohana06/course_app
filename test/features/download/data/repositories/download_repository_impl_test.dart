import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:course_app/core/utils/storage_directory_provider.dart';
import 'package:course_app/features/course/domain/entities/lesson.dart';
import 'package:course_app/features/download/domain/entities/download_item.dart';
import 'package:course_app/features/download/data/datasources/download_local_data_source.dart';
import 'package:course_app/features/download/data/datasources/download_network_data_source.dart';
import 'package:course_app/features/download/data/repositories/download_repository_impl.dart';

class MockDownloadLocalDataSource extends Mock implements DownloadLocalDataSource {}
class MockDownloadNetworkDataSource extends Mock implements DownloadNetworkDataSource {}
class MockStorageDirectoryHelper extends Mock implements StorageDirectoryHelper {}

void main() {
  late MockDownloadLocalDataSource mockLocalDataSource;
  late MockDownloadNetworkDataSource mockNetworkDataSource;
  late MockStorageDirectoryHelper mockStorageHelper;
  late DownloadRepositoryImpl repository;

  const dummyLesson = Lesson(
    id: 'l1',
    courseId: 'c1',
    order: 1,
    title: 'Lesson 1',
    duration: '10:00',
    durationSeconds: 600,
    videoUrl: 'https://example.com/v1.mp4',
    summary: 'Intro',
  );

  setUpAll(() {
    registerFallbackValue(
      const DownloadItem(
        lessonId: 'fallback_l',
        courseId: 'fallback_c',
        title: 'fallback_t',
        videoUrl: 'fallback_u',
      ),
    );
  });

  setUp(() {
    mockLocalDataSource = MockDownloadLocalDataSource();
    mockNetworkDataSource = MockDownloadNetworkDataSource();
    mockStorageHelper = MockStorageDirectoryHelper();

    when(() => mockStorageHelper.getDownloadDirectoryPath())
        .thenAnswer((_) async => '/mock/downloads');

    repository = DownloadRepositoryImpl(
      localDataSource: mockLocalDataSource,
      networkDataSource: mockNetworkDataSource,
      storageHelper: mockStorageHelper,
    );
  });

  group('DownloadRepositoryImpl', () {
    test('getDownload returns item from localDataSource', () async {
      const item = DownloadItem(
        lessonId: 'l1',
        courseId: 'c1',
        title: 'Lesson 1',
        videoUrl: 'https://example.com/v1.mp4',
        status: DownloadStatus.completed,
        localPath: '/mock/downloads/l1.mp4',
      );

      when(() => mockLocalDataSource.getDownloadItem('l1'))
          .thenAnswer((_) async => item);

      final result = await repository.getDownload('l1');

      expect(result, equals(item));
      verify(() => mockLocalDataSource.getDownloadItem('l1')).called(1);
    });

    test('getAllDownloads returns all saved download items', () async {
      const items = [
        DownloadItem(
          lessonId: 'l1',
          courseId: 'c1',
          title: 'Lesson 1',
          videoUrl: 'https://example.com/v1.mp4',
        ),
      ];

      when(() => mockLocalDataSource.getAllDownloadItems())
          .thenAnswer((_) async => items);

      final result = await repository.getAllDownloads();

      expect(result.length, 1);
      expect(result.first.lessonId, 'l1');
      verify(() => mockLocalDataSource.getAllDownloadItems()).called(1);
    });

    test('startDownload successfully downloads video and updates status to completed', () async {
      when(() => mockLocalDataSource.getDownloadItem('l1'))
          .thenAnswer((_) async => null);
      when(() => mockLocalDataSource.saveDownloadItem(any()))
          .thenAnswer((_) async {});

      when(() => mockNetworkDataSource.downloadFile(
            url: any(named: 'url'),
            savePath: any(named: 'savePath'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
            cancelToken: any(named: 'cancelToken'),
          )).thenAnswer((invocation) async {
        final onProgress = invocation.namedArguments[#onReceiveProgress]
            as void Function(int received, int total)?;
        onProgress?.call(500, 1000);
        onProgress?.call(1000, 1000);
      });

      final states = <DownloadItem>[];
      final subscription = repository.watchDownload('l1').listen(states.add);

      await repository.startDownload(dummyLesson);
      await pumpEventQueue();

      expect(states.isNotEmpty, isTrue);
      expect(states.last.status, DownloadStatus.completed);
      expect(states.last.progress, 1.0);
      expect(states.last.localPath, '/mock/downloads/l1.mp4');

      verify(() => mockLocalDataSource.saveDownloadItem(any())).called(greaterThanOrEqualTo(1));
      await subscription.cancel();
    });

    test('startDownload handles network failure gracefully and marks status as failed', () async {
      when(() => mockLocalDataSource.getDownloadItem('l1'))
          .thenAnswer((_) async => null);
      when(() => mockLocalDataSource.saveDownloadItem(any()))
          .thenAnswer((_) async {});
      when(() => mockLocalDataSource.deleteFile(any()))
          .thenAnswer((_) async {});

      when(() => mockNetworkDataSource.downloadFile(
            url: any(named: 'url'),
            savePath: any(named: 'savePath'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
            cancelToken: any(named: 'cancelToken'),
          )).thenThrow(Exception('Network timeout'));

      final states = <DownloadItem>[];
      final subscription = repository.watchDownload('l1').listen(states.add);

      await repository.startDownload(dummyLesson);
      await pumpEventQueue();

      expect(states.isNotEmpty, isTrue);
      expect(states.last.status, DownloadStatus.failed);
      expect(states.last.errorMessage, contains('Network timeout'));

      await subscription.cancel();
    });

    test('deleteDownloadedVideo deletes local file and metadata', () async {
      const item = DownloadItem(
        lessonId: 'l1',
        courseId: 'c1',
        title: 'Lesson 1',
        videoUrl: 'url',
        localPath: '/mock/downloads/l1.mp4',
        status: DownloadStatus.completed,
      );

      when(() => mockLocalDataSource.getDownloadItem('l1'))
          .thenAnswer((_) async => item);
      when(() => mockLocalDataSource.deleteFile('/mock/downloads/l1.mp4'))
          .thenAnswer((_) async {});
      when(() => mockLocalDataSource.removeDownloadItem('l1'))
          .thenAnswer((_) async {});

      final states = <DownloadItem>[];
      final subscription = repository.watchDownload('l1').listen(states.add);

      await repository.deleteDownloadedVideo('l1');
      await pumpEventQueue();

      verify(() => mockLocalDataSource.deleteFile('/mock/downloads/l1.mp4')).called(1);
      verify(() => mockLocalDataSource.removeDownloadItem('l1')).called(1);
      expect(states.last.status, DownloadStatus.notDownloaded);

      await subscription.cancel();
    });
  });
}
