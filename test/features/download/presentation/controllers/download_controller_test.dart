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
  });
}
