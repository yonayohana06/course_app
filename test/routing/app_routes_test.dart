import 'package:flutter_test/flutter_test.dart';
import 'package:course_app/routing/app_routes.dart';

void main() {
  group('AppRoutes Unit Tests', () {
    test('constants have expected path strings', () {
      expect(AppRoutes.root, '/');
      expect(AppRoutes.courses, '/courses');
      expect(AppRoutes.downloads, '/downloads');
      expect(AppRoutes.courseDetailPattern, ':courseId');
      expect(AppRoutes.lessonPlayerPattern, 'lessons/:lessonId');
    });

    test('constants have expected route names', () {
      expect(AppRoutes.coursesName, 'courses');
      expect(AppRoutes.courseDetailName, 'course_detail');
      expect(AppRoutes.lessonPlayerName, 'lesson_player');
      expect(AppRoutes.downloadsName, 'downloads');
    });

    test('courseDetail builder constructs correct parameterized path', () {
      expect(AppRoutes.courseDetail('c101'), '/courses/c101');
      expect(
        AppRoutes.courseDetail('flutter-advanced'),
        '/courses/flutter-advanced',
      );
    });

    test('lessonPlayer builder constructs correct parameterized path', () {
      expect(
        AppRoutes.lessonPlayer('c101', 'l501'),
        '/courses/c101/lessons/l501',
      );
      expect(
        AppRoutes.lessonPlayer('course-1', 'lesson-202'),
        '/courses/course-1/lessons/lesson-202',
      );
    });
  });
}
