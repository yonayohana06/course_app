import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:course_app/features/course/domain/entities/lesson.dart';
import 'package:course_app/features/download/domain/entities/download_item.dart';
import 'package:course_app/features/download/domain/repositories/download_repository.dart';
import 'package:course_app/features/download/data/repositories/download_repository_impl.dart';
import 'package:course_app/features/download/presentation/controllers/download_controller.dart';

class MockDownloadRepository extends Mock implements DownloadRepository {}

void main() {
  const dummyLesson = Lesson(
    id: 'l1',
    courseId: 'c1',
    order: 1,
    title: 'Lesson 1',
    duration: '10:00',
    durationSeconds: 600,
    videoUrl: 'https://example.com/v1.mp4',
    summary: 'Summary',
  );

  group('DownloadController', () {
    late MockDownloadRepository mockRepo;

    setUp(() {
      mockRepo = MockDownloadRepository();
    });

    test('loads existing downloads on initialization', () async {
      const existing = DownloadItem(
        lessonId: 'l1',
        courseId: 'c1',
        title: 'Lesson 1',
        videoUrl: 'url',
        status: DownloadStatus.completed,
      );

      when(() => mockRepo.getAllDownloads()).thenAnswer((_) async => [existing]);

      final container = ProviderContainer(
        overrides: [
          downloadRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      container.read(downloadListControllerProvider);
      await pumpEventQueue();

      final state = container.read(downloadListControllerProvider);
      expect(state['l1'], equals(existing));
      expect(container.read(lessonDownloadStateProvider('l1')), equals(existing));
    });

    test('startDownload invokes repository and updates item via stream', () async {
      final streamController = StreamController<DownloadItem>.broadcast();
      addTearDown(streamController.close);

      when(() => mockRepo.getAllDownloads()).thenAnswer((_) async => []);
      when(() => mockRepo.startDownload(dummyLesson)).thenAnswer((_) async {});
      when(() => mockRepo.watchDownload('l1')).thenAnswer((_) => streamController.stream);

      final container = ProviderContainer(
        overrides: [
          downloadRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(downloadListControllerProvider.notifier);
      await controller.startDownload(dummyLesson);

      verify(() => mockRepo.startDownload(dummyLesson)).called(1);

      // Emit download progress
      streamController.add(const DownloadItem(
        lessonId: 'l1',
        courseId: 'c1',
        title: 'Lesson 1',
        videoUrl: 'url',
        status: DownloadStatus.downloading,
        progress: 0.5,
      ));
      await pumpEventQueue();

      final item = container.read(lessonDownloadStateProvider('l1'));
      expect(item, isNotNull);
      expect(item!.status, DownloadStatus.downloading);
      expect(item.progress, 0.5);
    });

    test('deleteDownload invokes repository and removes item from state', () async {
      const existing = DownloadItem(
        lessonId: 'l1',
        courseId: 'c1',
        title: 'Lesson 1',
        videoUrl: 'url',
        status: DownloadStatus.completed,
      );
      when(() => mockRepo.getAllDownloads()).thenAnswer((_) async => [existing]);
      when(() => mockRepo.deleteDownloadedVideo('l1')).thenAnswer((_) async {});

      final container = ProviderContainer(
        overrides: [
          downloadRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(downloadListControllerProvider.notifier);
      await pumpEventQueue();

      expect(container.read(lessonDownloadStateProvider('l1')), isNotNull);

      await controller.deleteDownload('l1');

      verify(() => mockRepo.deleteDownloadedVideo('l1')).called(1);
      expect(container.read(lessonDownloadStateProvider('l1')), isNull);
    });

    test('completedDownloadsProvider filters only completed items', () async {
      const item1 = DownloadItem(
        lessonId: 'l1',
        courseId: 'c1',
        title: 'Completed 1',
        videoUrl: 'url1',
        status: DownloadStatus.completed,
        totalBytes: 1024 * 1024 * 5,
      );
      const item2 = DownloadItem(
        lessonId: 'l2',
        courseId: 'c1',
        title: 'Downloading 2',
        videoUrl: 'url2',
        status: DownloadStatus.downloading,
      );
      when(() => mockRepo.getAllDownloads()).thenAnswer((_) async => [item1, item2]);

      final container = ProviderContainer(
        overrides: [downloadRepositoryProvider.overrideWithValue(mockRepo)],
      );
      addTearDown(container.dispose);

      container.read(downloadListControllerProvider);
      await pumpEventQueue();

      final completed = container.read(completedDownloadsProvider);
      expect(completed.length, 1);
      expect(completed.first.lessonId, 'l1');
    });

    test('activeDownloadsProvider filters items currently downloading', () async {
      const item1 = DownloadItem(
        lessonId: 'l1',
        courseId: 'c1',
        title: 'Completed 1',
        videoUrl: 'url1',
        status: DownloadStatus.completed,
      );
      const item2 = DownloadItem(
        lessonId: 'l2',
        courseId: 'c1',
        title: 'Downloading 2',
        videoUrl: 'url2',
        status: DownloadStatus.downloading,
      );
      when(() => mockRepo.getAllDownloads()).thenAnswer((_) async => [item1, item2]);

      final container = ProviderContainer(
        overrides: [downloadRepositoryProvider.overrideWithValue(mockRepo)],
      );
      addTearDown(container.dispose);

      container.read(downloadListControllerProvider);
      await pumpEventQueue();

      final active = container.read(activeDownloadsProvider);
      expect(active.length, 1);
      expect(active.first.lessonId, 'l2');
    });

    test('totalDownloadedBytesProvider sums bytes of completed downloads', () async {
      const item1 = DownloadItem(
        lessonId: 'l1',
        courseId: 'c1',
        title: 'Lesson 1',
        videoUrl: 'url1',
        status: DownloadStatus.completed,
        totalBytes: 1024 * 1024 * 10,
      );
      const item2 = DownloadItem(
        lessonId: 'l2',
        courseId: 'c1',
        title: 'Lesson 2',
        videoUrl: 'url2',
        status: DownloadStatus.completed,
        totalBytes: 1024 * 1024 * 15,
      );
      const item3 = DownloadItem(
        lessonId: 'l3',
        courseId: 'c1',
        title: 'Lesson 3',
        videoUrl: 'url3',
        status: DownloadStatus.downloading,
        totalBytes: 1024 * 1024 * 20,
      );
      when(() => mockRepo.getAllDownloads()).thenAnswer((_) async => [item1, item2, item3]);

      final container = ProviderContainer(
        overrides: [downloadRepositoryProvider.overrideWithValue(mockRepo)],
      );
      addTearDown(container.dispose);

      container.read(downloadListControllerProvider);
      await pumpEventQueue();

      final totalBytes = container.read(totalDownloadedBytesProvider);
      expect(totalBytes, 1024 * 1024 * 25);
    });

    test('formatFileSize formats byte amounts into human readable string', () {
      expect(formatFileSize(0), '0 B');
      expect(formatFileSize(500), '500 B');
      expect(formatFileSize(1024), '1.0 KB');
      expect(formatFileSize(1024 * 1024 * 15), '15.0 MB');
      expect(formatFileSize(1024 * 1024 * 1024 * 2), '2.0 GB');
    });
  });
}
