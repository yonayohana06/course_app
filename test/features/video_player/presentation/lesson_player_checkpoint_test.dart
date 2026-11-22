import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:course_app/features/course/domain/entities/course.dart';
import 'package:course_app/features/course/domain/entities/instructor.dart';
import 'package:course_app/features/course/domain/entities/lesson.dart';
import 'package:course_app/features/course/domain/repositories/course_repository.dart';
import 'package:course_app/features/download/domain/repositories/download_repository.dart';
import 'package:course_app/features/video_player/domain/entities/playback_checkpoint.dart';
import 'package:course_app/features/video_player/domain/repositories/playback_checkpoint_repository.dart';
import 'package:course_app/features/video_player/presentation/widgets/resume_playback_banner.dart';

class MockCourseRepository extends Mock implements CourseRepository {}

class MockDownloadRepository extends Mock implements DownloadRepository {}

class MockPlaybackCheckpointRepository extends Mock
    implements PlaybackCheckpointRepository {}

void main() {
  late MockCourseRepository mockCourseRepo;
  late MockDownloadRepository mockDownloadRepo;
  late MockPlaybackCheckpointRepository mockCheckpointRepo;

  const dummyLesson = Lesson(
    id: 'lesson-101',
    courseId: 'course-1',
    order: 1,
    title: 'Intro to Flutter',
    duration: '10:00',
    durationSeconds: 600,
    videoUrl: 'https://example.com/v1.mp4',
    summary: 'Summary 1',
  );

  const dummyCourse = Course(
    id: 'course-1',
    title: 'Flutter Mastery',
    tagline: 'Tagline',
    description: 'Description',
    instructor: Instructor(name: 'Jane', role: 'Dev', avatarUrl: ''),
    thumbnailUrl: '',
    category: 'Mobile',
    level: 'Beginner',
    totalDuration: '10 min',
    rating: 5.0,
    lessonsCount: 1,
    lessons: [dummyLesson],
  );

  final sampleCheckpoint = PlaybackCheckpoint(
    lessonId: 'lesson-101',
    positionSeconds: 150, // 02:30
    totalDurationSeconds: 600,
    updatedAt: DateTime(2026, 11, 22),
  );

  setUp(() {
    mockCourseRepo = MockCourseRepository();
    mockDownloadRepo = MockDownloadRepository();
    mockCheckpointRepo = MockPlaybackCheckpointRepository();

    when(() => mockCourseRepo.getCourseById('course-1'))
        .thenAnswer((_) async => dummyCourse);
    when(() => mockDownloadRepo.getAllDownloads()).thenAnswer((_) async => []);
    when(() => mockCheckpointRepo.getAllCheckpoints())
        .thenAnswer((_) async => {'lesson-101': sampleCheckpoint});
  });

  group('ResumePlaybackBanner Integration Tests', () {
    testWidgets(
      'shows ResumePlaybackBanner with correct time when valid checkpoint exists',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  const SizedBox.expand(),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    right: 8,
                    child: ResumePlaybackBanner(
                      checkpoint: sampleCheckpoint,
                      onResume: () {},
                      onRestart: () {},
                      onDismiss: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.byType(ResumePlaybackBanner), findsOneWidget);
        expect(find.text('Lanjutkan dari 02:30?'), findsOneWidget);
        expect(find.text('Lanjutkan'), findsOneWidget);
        expect(find.text('Dari Awal'), findsOneWidget);
      },
    );
  });
}
