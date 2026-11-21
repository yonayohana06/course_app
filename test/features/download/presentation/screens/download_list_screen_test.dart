import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:course_app/features/download/domain/entities/download_item.dart';
import 'package:course_app/features/download/domain/repositories/download_repository.dart';
import 'package:course_app/features/download/data/repositories/download_repository_impl.dart';
import 'package:course_app/features/download/presentation/screens/download_list_screen.dart';

class MockDownloadRepository extends Mock implements DownloadRepository {}

void main() {
  group('DownloadListScreen Widget Tests', () {
    late MockDownloadRepository mockRepo;

    setUp(() {
      mockRepo = MockDownloadRepository();
    });

    Widget createWidgetUnderTest(Widget child) {
      return ProviderScope(
        overrides: [downloadRepositoryProvider.overrideWithValue(mockRepo)],
        child: MaterialApp(home: child),
      );
    }

    testWidgets('renders empty state when there are no downloads', (
      tester,
    ) async {
      when(() => mockRepo.getAllDownloads()).thenAnswer((_) async => []);

      await tester.pumpWidget(
        createWidgetUnderTest(const DownloadListScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Video Offline'), findsOneWidget);
      expect(find.text('Belum Ada Video Tersimpan'), findsOneWidget);
      expect(find.text('Jelajahi Kursus'), findsOneWidget);
    });

    testWidgets('renders header stats and list of downloaded videos', (
      tester,
    ) async {
      const item1 = DownloadItem(
        lessonId: 'l1',
        courseId: 'c1',
        title: 'Video Lesson 1',
        videoUrl: 'https://example.com/v1.mp4',
        status: DownloadStatus.completed,
        totalBytes: 10 * 1024 * 1024, // 10MB
      );
      const item2 = DownloadItem(
        lessonId: 'l2',
        courseId: 'c1',
        title: 'Video Lesson 2',
        videoUrl: 'https://example.com/v2.mp4',
        status: DownloadStatus.completed,
        totalBytes: 20 * 1024 * 1024, // 20MB
      );

      when(() => mockRepo.getAllDownloads())
          .thenAnswer((_) async => [item1, item2]);

      await tester.pumpWidget(
        createWidgetUnderTest(const DownloadListScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Video Lesson 1'), findsOneWidget);
      expect(find.text('Video Lesson 2'), findsOneWidget);
      expect(find.textContaining('Total: 2 Video Tersimpan'), findsWidgets);
      expect(find.textContaining('30.0 MB'), findsOneWidget);
    });

    testWidgets(
      'deleting an item shows confirmation dialog and removes it upon confirm',
      (tester) async {
        const item1 = DownloadItem(
          lessonId: 'l1',
          courseId: 'c1',
          title: 'Video Lesson 1',
          videoUrl: 'https://example.com/v1.mp4',
          status: DownloadStatus.completed,
          totalBytes: 10 * 1024 * 1024,
        );

        when(() => mockRepo.getAllDownloads()).thenAnswer((_) async => [item1]);
        when(() => mockRepo.deleteDownloadedVideo('l1'))
            .thenAnswer((_) async {});

        await tester.pumpWidget(
          createWidgetUnderTest(const DownloadListScreen()),
        );
        await tester.pumpAndSettle();

        expect(find.text('Video Lesson 1'), findsOneWidget);

        // Tap delete icon button
        await tester.tap(find.byTooltip('Hapus Unduhan'));
        await tester.pumpAndSettle();

        expect(find.text('Hapus Video Offline?'), findsOneWidget);
        expect(find.text('Ya, Hapus'), findsOneWidget);

        await tester.tap(find.text('Ya, Hapus'));
        await tester.pumpAndSettle();

        verify(() => mockRepo.deleteDownloadedVideo('l1')).called(1);
        expect(find.text('Belum Ada Video Tersimpan'), findsOneWidget);
        expect(
          find.text('Video "Video Lesson 1" berhasil dihapus.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'renders 2-column grid in iPhone 15 landscape (852x393) without bottom overflow for 2-line title',
      (tester) async {
        tester.view.physicalSize = const Size(852, 393);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const itemWithLongTitle = DownloadItem(
          lessonId: 'l1',
          courseId: 'c1',
          courseTitle: 'Flutter Development Tools & Architecture',
          title: 'Package & Extension VS Code in Flutter',
          videoUrl: 'https://example.com/v1.mp4',
          status: DownloadStatus.completed,
          totalBytes: 17 * 1024 * 1024,
        );

        when(() => mockRepo.getAllDownloads())
            .thenAnswer((_) async => [itemWithLongTitle]);

        await tester.pumpWidget(
          createWidgetUnderTest(const DownloadListScreen()),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          find.text('Package & Extension VS Code in Flutter'),
          findsOneWidget,
        );
        expect(
          find.text('Flutter Development Tools & Architecture'),
          findsOneWidget,
        );
      },
    );
  });
}
