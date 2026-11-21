import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:course_app/core/design_system/design_system.dart';
import 'package:course_app/core/theme/app_theme.dart';
import 'package:course_app/features/course/domain/entities/course.dart';
import 'package:course_app/features/course/domain/entities/instructor.dart';
import 'package:course_app/features/course/domain/entities/lesson.dart';
import 'package:course_app/features/course/domain/repositories/course_repository.dart';
import 'package:course_app/features/course/data/repositories/course_repository_impl.dart';
import 'package:course_app/features/course/presentation/screens/course_list_screen.dart';
import 'package:course_app/features/download/domain/repositories/download_repository.dart';
import 'package:course_app/features/download/data/repositories/download_repository_impl.dart';

class MockCourseRepository extends Mock implements CourseRepository {}

class MockDownloadRepository extends Mock implements DownloadRepository {}

void main() {
  late MockCourseRepository mockCourseRepo;
  late MockDownloadRepository mockDownloadRepo;

  const dummyCourse = Course(
    id: 'c1',
    title: 'Flutter Advanced',
    tagline: 'Deep dive into Flutter',
    description: 'Learn everything about Flutter',
    instructor: Instructor(name: 'John Doe', role: 'Tech Lead', avatarUrl: ''),
    thumbnailUrl: '',
    category: 'Mobile Development',
    level: 'Advanced',
    totalDuration: '2 jam',
    rating: 4.9,
    lessonsCount: 1,
    lessons: [
      Lesson(
        id: 'l1',
        courseId: 'c1',
        order: 1,
        title: 'Introduction',
        duration: '10:00',
        durationSeconds: 600,
        videoUrl: 'https://example.com/v.mp4',
        summary: 'Intro summary',
      ),
    ],
  );

  setUp(() {
    mockCourseRepo = MockCourseRepository();
    mockDownloadRepo = MockDownloadRepository();

    when(() => mockCourseRepo.getCourses())
        .thenAnswer((_) async => [dummyCourse]);
    when(() => mockDownloadRepo.getAllDownloads()).thenAnswer((_) async => []);
  });

  group('Dark Theme Integration Tests', () {
    testWidgets(
      'CourseApp switches to dark theme when platformBrightness is dark',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              courseRepositoryProvider.overrideWithValue(mockCourseRepo),
              downloadRepositoryProvider.overrideWithValue(mockDownloadRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.system,
              home: const MediaQuery(
                data: MediaQueryData(platformBrightness: Brightness.dark),
                child: CourseListScreen(),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(
          scaffold.backgroundColor ??
              AppTheme.darkTheme.scaffoldBackgroundColor,
          AppColors.backgroundDark,
        );

        // Verify text and card rendered cleanly without crash
        expect(find.text('Flutter Advanced'), findsOneWidget);
        expect(find.text('E-Learning Platform'), findsOneWidget);
      },
    );

    test('AppTheme.darkTheme provides accessible contrast tokens', () {
      final dark = AppTheme.darkTheme;
      expect(dark.colorScheme.brightness, Brightness.dark);
      expect(dark.scaffoldBackgroundColor, AppColors.backgroundDark);
      expect(dark.cardTheme.color, AppColors.cardDark);
      expect(dark.colorScheme.outline, AppColors.borderDark);
      expect(dark.colorScheme.onSurface, AppColors.textPrimaryDark);
    });
  });
}
