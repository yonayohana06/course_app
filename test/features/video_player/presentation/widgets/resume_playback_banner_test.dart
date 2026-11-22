import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:course_app/features/video_player/domain/entities/playback_checkpoint.dart';
import 'package:course_app/features/video_player/presentation/widgets/resume_playback_banner.dart';

void main() {
  final sampleCheckpoint = PlaybackCheckpoint(
    lessonId: 'l1',
    positionSeconds: 195, // 03:15
    totalDurationSeconds: 600,
    updatedAt: DateTime(2026, 11, 22),
  );

  group('ResumePlaybackBanner Widget Tests', () {
    testWidgets('renders checkpoint timestamp and action buttons', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResumePlaybackBanner(
              checkpoint: sampleCheckpoint,
              onResume: () {},
              onRestart: () {},
              onDismiss: () {},
            ),
          ),
        ),
      );

      expect(find.text('Lanjutkan dari 03:15?'), findsOneWidget);
      expect(find.text('Lanjutkan'), findsOneWidget);
      expect(find.text('Dari Awal'), findsOneWidget);
      expect(find.byKey(const Key('resume_playback_banner_close')), findsOneWidget);
    });

    testWidgets('tapping onResume triggers callback', (tester) async {
      bool resumed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResumePlaybackBanner(
              checkpoint: sampleCheckpoint,
              onResume: () => resumed = true,
              onRestart: () {},
              onDismiss: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('Lanjutkan'));
      await tester.pump();

      expect(resumed, isTrue);
    });

    testWidgets('tapping onRestart triggers callback', (tester) async {
      bool restarted = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResumePlaybackBanner(
              checkpoint: sampleCheckpoint,
              onResume: () {},
              onRestart: () => restarted = true,
              onDismiss: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('Dari Awal'));
      await tester.pump();

      expect(restarted, isTrue);
    });

    testWidgets('tapping close icon triggers onDismiss callback', (
      tester,
    ) async {
      bool dismissed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResumePlaybackBanner(
              checkpoint: sampleCheckpoint,
              onResume: () {},
              onRestart: () {},
              onDismiss: () => dismissed = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('resume_playback_banner_close')));
      await tester.pump();

      expect(dismissed, isTrue);
    });

    testWidgets('renders wording at the top and buttons at the bottom', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ResumePlaybackBanner(
                checkpoint: sampleCheckpoint,
                onResume: () {},
                onRestart: () {},
                onDismiss: () {},
              ),
            ),
          ),
        ),
      );

      final textTop = tester.getTopLeft(find.text('Lanjutkan dari 03:15?')).dy;
      final resumeBtnTop = tester.getTopLeft(find.text('Lanjutkan')).dy;
      final restartBtnTop = tester.getTopLeft(find.text('Dari Awal')).dy;

      expect(textTop, lessThan(resumeBtnTop));
      expect(textTop, lessThan(restartBtnTop));
    });
  });
}
