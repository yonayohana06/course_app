import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:course_app/features/download/domain/entities/download_item.dart';
import 'package:course_app/features/download/presentation/widgets/offline_video_card.dart';

void main() {
  group('OfflineVideoCard Widget Tests', () {
    const dummyItem = DownloadItem(
      lessonId: 'l1',
      courseId: 'c1',
      courseTitle: 'Tutorial Flutter Pemula',
      title: 'Dasar Pemrograman Flutter & Dart',
      videoUrl: 'https://example.com/v1.mp4',
      status: DownloadStatus.completed,
      localPath: '/data/user/0/com.example/files/downloads/l1.mp4',
      totalBytes: 15 * 1024 * 1024, // 15MB
    );

    testWidgets('renders lesson title, course info, offline badge, formatted file size, and handles tap',
        (tester) async {
      bool tapped = false;
      bool deleted = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OfflineVideoCard(
              item: dummyItem,
              onTap: () => tapped = true,
              onDelete: () => deleted = true,
            ),
          ),
        ),
      );

      expect(find.text('Tutorial Flutter Pemula'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(OfflineVideoCard),
          matching: find.byType(Icon),
        ),
        findsWidgets,
      );
      expect(find.text('Dasar Pemrograman Flutter & Dart'), findsOneWidget);
      expect(find.text('Offline'), findsOneWidget);
      expect(find.textContaining('15.0 MB'), findsOneWidget);

      await tester.tap(find.text('Dasar Pemrograman Flutter & Dart'));
      await tester.pump();
      expect(tapped, isTrue);
      expect(deleted, isFalse);
    });

    testWidgets('triggers onDelete when delete button is pressed', (tester) async {
      bool deleted = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OfflineVideoCard(
              item: dummyItem,
              onTap: () {},
              onDelete: () => deleted = true,
            ),
          ),
        ),
      );

      expect(find.byTooltip('Hapus Unduhan'), findsOneWidget);
      await tester.tap(find.byTooltip('Hapus Unduhan'));
      await tester.pump();

      expect(deleted, isTrue);
    });
  });
}
