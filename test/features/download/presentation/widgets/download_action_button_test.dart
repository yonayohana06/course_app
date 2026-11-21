import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:course_app/features/course/domain/entities/lesson.dart';
import 'package:course_app/features/download/domain/entities/download_item.dart';
import 'package:course_app/features/download/domain/repositories/download_repository.dart';
import 'package:course_app/features/download/data/repositories/download_repository_impl.dart';
import 'package:course_app/features/download/presentation/widgets/download_action_button.dart';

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

  group('DownloadActionButton', () {
    late MockDownloadRepository mockRepo;

    setUp(() {
      mockRepo = MockDownloadRepository();
    });

    Widget createWidgetUnderTest(Widget child) {
      return ProviderScope(
        overrides: [
          downloadRepositoryProvider.overrideWithValue(mockRepo),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: child,
          ),
        ),
      );
    }

    testWidgets('renders download icon when not downloaded and tapping starts download', (tester) async {
      when(() => mockRepo.getAllDownloads()).thenAnswer((_) async => []);
      when(() => mockRepo.startDownload(dummyLesson)).thenAnswer((_) async {});
      when(() => mockRepo.watchDownload('l1')).thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(createWidgetUnderTest(const DownloadActionButton(lesson: dummyLesson)));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.download_for_offline_outlined), findsOneWidget);

      await tester.tap(find.byType(DownloadActionButton));
      await tester.pump();

      verify(() => mockRepo.startDownload(dummyLesson)).called(1);
    });

    testWidgets('renders progress indicator when downloading', (tester) async {
      const downloadingItem = DownloadItem(
        lessonId: 'l1',
        courseId: 'c1',
        title: 'Lesson 1',
        videoUrl: 'url',
        status: DownloadStatus.downloading,
        progress: 0.45,
      );

      when(() => mockRepo.getAllDownloads()).thenAnswer((_) async => [downloadingItem]);
      when(() => mockRepo.watchDownload('l1')).thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(createWidgetUnderTest(const DownloadActionButton(lesson: dummyLesson)));
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('45%'), findsOneWidget);
    });

    testWidgets('renders checkmark when completed and allows deletion', (tester) async {
      const completedItem = DownloadItem(
        lessonId: 'l1',
        courseId: 'c1',
        title: 'Lesson 1',
        videoUrl: 'url',
        status: DownloadStatus.completed,
        localPath: '/storage/l1.mp4',
      );

      when(() => mockRepo.getAllDownloads()).thenAnswer((_) async => [completedItem]);
      when(() => mockRepo.deleteDownloadedVideo('l1')).thenAnswer((_) async {});
      when(() => mockRepo.watchDownload('l1')).thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(createWidgetUnderTest(const DownloadActionButton(lesson: dummyLesson)));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

      // Tap to open options
      await tester.tap(find.byType(DownloadActionButton));
      await tester.pumpAndSettle();

      expect(find.text('Hapus Unduhan'), findsOneWidget);
      await tester.tap(find.text('Hapus Unduhan'));
      await tester.pumpAndSettle();

      // Confirm in the deletion dialog
      expect(find.text('Hapus Video Offline?'), findsOneWidget);
      expect(find.text('Ya, Hapus'), findsOneWidget);
      await tester.tap(find.text('Ya, Hapus'));
      await tester.pumpAndSettle();

      verify(() => mockRepo.deleteDownloadedVideo('l1')).called(1);
      expect(find.byIcon(Icons.download_for_offline_outlined), findsOneWidget);
      expect(find.text('Video "Lesson 1" berhasil dihapus dari perangkat.'), findsOneWidget);
    });
  });
}
