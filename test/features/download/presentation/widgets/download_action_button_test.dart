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
        overrides: [downloadRepositoryProvider.overrideWithValue(mockRepo)],
        child: MaterialApp(home: Scaffold(body: child)),
      );
    }

    testWidgets(
      'renders download action when not downloaded and tapping starts download',
      (tester) async {
        when(() => mockRepo.getAllDownloads()).thenAnswer((_) async => []);
        when(() => mockRepo.startDownload(dummyLesson))
            .thenAnswer((_) async {});
        when(() => mockRepo.watchDownload('l1'))
            .thenAnswer((_) => const Stream.empty());

        await tester.pumpWidget(
          createWidgetUnderTest(
            const DownloadActionButton(lesson: dummyLesson),
          ),
        );
        await tester.pumpAndSettle();

        // Best Practice: Verify by user-facing Tooltip rather than fragile icon glyph
        expect(
          find.byTooltip('Unduh video untuk ditonton offline'),
          findsOneWidget,
        );

        await tester.tap(find.byTooltip('Unduh video untuk ditonton offline'));
        await tester.pump();

        verify(() => mockRepo.startDownload(dummyLesson)).called(1);
      },
    );

    testWidgets('renders progress indicator when downloading', (tester) async {
      const downloadingItem = DownloadItem(
        lessonId: 'l1',
        courseId: 'c1',
        title: 'Lesson 1',
        videoUrl: 'url',
        status: DownloadStatus.downloading,
        progress: 0.45,
      );

      when(() => mockRepo.getAllDownloads())
          .thenAnswer((_) async => [downloadingItem]);
      when(() => mockRepo.watchDownload('l1'))
          .thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(
        createWidgetUnderTest(const DownloadActionButton(lesson: dummyLesson)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('45%'), findsOneWidget);
      expect(
        find.byTooltip('Mengunduh (45%). Ketuk untuk membatalkan.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'renders completed state and allows deletion with confirmation dialog',
      (tester) async {
        const completedItem = DownloadItem(
          lessonId: 'l1',
          courseId: 'c1',
          title: 'Lesson 1',
          videoUrl: 'url',
          status: DownloadStatus.completed,
          localPath: '/storage/l1.mp4',
        );

        when(() => mockRepo.getAllDownloads())
            .thenAnswer((_) async => [completedItem]);
        when(() => mockRepo.deleteDownloadedVideo('l1'))
            .thenAnswer((_) async {});
        when(() => mockRepo.watchDownload('l1'))
            .thenAnswer((_) => const Stream.empty());

        await tester.pumpWidget(
          createWidgetUnderTest(
            const DownloadActionButton(lesson: dummyLesson),
          ),
        );
        await tester.pumpAndSettle();

        // Best Practice: Verify by user-facing Tooltip
        expect(
          find.byTooltip('Tersimpan Offline. Ketuk untuk opsi.'),
          findsOneWidget,
        );

        // Tap to open options
        await tester.tap(
          find.byTooltip('Tersimpan Offline. Ketuk untuk opsi.'),
        );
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

        // Best Practice: Verify state reset by Tooltip and success notification
        expect(
          find.byTooltip('Unduh video untuk ditonton offline'),
          findsOneWidget,
        );
        expect(
          find.text('Video "Lesson 1" berhasil dihapus dari perangkat.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'tapping progress indicator shows cancel confirmation dialog with balanced action buttons',
      (tester) async {
        const downloadingItem = DownloadItem(
          lessonId: 'l1',
          courseId: 'c1',
          title: 'Lesson 1',
          videoUrl: 'url',
          status: DownloadStatus.downloading,
          progress: 0.5,
        );

        when(() => mockRepo.getAllDownloads())
            .thenAnswer((_) async => [downloadingItem]);
        when(() => mockRepo.cancelDownload('l1')).thenAnswer((_) async {});
        when(() => mockRepo.watchDownload('l1'))
            .thenAnswer((_) => const Stream.empty());

        await tester.pumpWidget(
          createWidgetUnderTest(
            const DownloadActionButton(lesson: dummyLesson),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byTooltip('Mengunduh (50%). Ketuk untuk membatalkan.'),
        );
        await tester.pumpAndSettle();

        expect(find.text('Batalkan Unduhan?'), findsOneWidget);
        expect(find.text('Ya, Batalkan'), findsOneWidget);
        expect(find.text('Lanjutkan'), findsOneWidget);

        await tester.tap(find.text('Ya, Batalkan'));
        await tester.pumpAndSettle();

        verify(() => mockRepo.cancelDownload('l1')).called(1);
      },
    );

    testWidgets(
      'shows delete confirmation bottom sheet in landscape mode without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(852, 393);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const completedItem = DownloadItem(
          lessonId: 'l1',
          courseId: 'c1',
          title: 'Pengenalan Flutter',
          videoUrl: 'https://example.com/v1.mp4',
          status: DownloadStatus.completed,
          localPath: '/storage/emulated/0/Android/data/com.yona.course_app/files/Download/downloads/videos/lesson-101.mp4',
        );

        when(() => mockRepo.getAllDownloads())
            .thenAnswer((_) async => [completedItem]);
        when(() => mockRepo.watchDownload('l1'))
            .thenAnswer((_) => const Stream.empty());

        await tester.pumpWidget(
          createWidgetUnderTest(
            const DownloadActionButton(lesson: dummyLesson),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byTooltip('Tersimpan Offline. Ketuk untuk opsi.'),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Kelola Video Terunduh'), findsOneWidget);
        expect(find.text('Hapus Unduhan'), findsOneWidget);
        expect(find.text('Tutup'), findsOneWidget);
        expect(find.text('Lokasi Berkas:'), findsNothing);
      },
    );

    testWidgets(
      'delete confirmation bottom sheet hugs content and is not fullscreen in portrait',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const completedItem = DownloadItem(
          lessonId: 'l1',
          courseId: 'c1',
          title: 'Pengenalan Flutter',
          videoUrl: 'https://example.com/v1.mp4',
          status: DownloadStatus.completed,
          localPath: '/storage/v1.mp4',
        );

        when(() => mockRepo.getAllDownloads())
            .thenAnswer((_) async => [completedItem]);
        when(() => mockRepo.watchDownload('l1'))
            .thenAnswer((_) => const Stream.empty());

        await tester.pumpWidget(
          createWidgetUnderTest(
            const DownloadActionButton(lesson: dummyLesson),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byTooltip('Tersimpan Offline. Ketuk untuk opsi.'),
        );
        await tester.pumpAndSettle();

        final sheetFinder = find.byType(BottomSheet);
        expect(sheetFinder, findsOneWidget);

        final sheetSize = tester.getSize(sheetFinder);
        // Verify sheet height is less than half the screen height (844), proving it is NOT fullscreen!
        expect(sheetSize.height, lessThan(420));
      },
    );
  });
}
