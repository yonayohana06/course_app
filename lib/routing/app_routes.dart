/// Centralized Route Definitions & Type-Safe Navigation Builders
///
/// Prevents hardcoded string typos and centralizes all route paths, route names,
/// and dynamic route parameter construction.
class AppRoutes {
  AppRoutes._();

  // Root & Top-Level Routes
  static const String root = '/';
  static const String courses = '/courses';
  static const String downloads = '/downloads';

  // Sub-Route Path Patterns (used in GoRoute path definitions)
  static const String courseDetailPattern = ':courseId';
  static const String lessonPlayerPattern = 'lessons/:lessonId';

  // Route Names (for named navigation if needed)
  static const String coursesName = 'courses';
  static const String courseDetailName = 'course_detail';
  static const String lessonPlayerName = 'lesson_player';
  static const String downloadsName = 'downloads';

  // Type-Safe Route Builders
  static String courseDetail(String courseId) => '/courses/$courseId';

  static String lessonPlayer(String courseId, String lessonId) =>
      '/courses/$courseId/lessons/$lessonId';
}
