import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/course/presentation/screens/course_list_screen.dart';
import '../features/course/presentation/screens/course_detail_screen.dart';
import '../features/download/presentation/screens/download_list_screen.dart';
import '../features/video_player/presentation/screens/lesson_player_screen.dart';
import 'app_routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.courses,
    routes: [
      GoRoute(
        path: AppRoutes.root,
        redirect: (context, state) => AppRoutes.courses,
      ),
      GoRoute(
        path: AppRoutes.downloads,
        name: AppRoutes.downloadsName,
        builder: (context, state) => const DownloadListScreen(),
      ),
      GoRoute(
        path: AppRoutes.courses,
        name: AppRoutes.coursesName,
        builder: (context, state) => const CourseListScreen(),
        routes: [
          GoRoute(
            path: AppRoutes.courseDetailPattern,
            name: AppRoutes.courseDetailName,
            builder: (context, state) {
              final courseId = state.pathParameters['courseId'] ?? '';
              return CourseDetailScreen(courseId: courseId);
            },
            routes: [
              GoRoute(
                path: AppRoutes.lessonPlayerPattern,
                name: AppRoutes.lessonPlayerName,
                builder: (context, state) {
                  final courseId = state.pathParameters['courseId'] ?? '';
                  final lessonId = state.pathParameters['lessonId'] ?? '';
                  return LessonPlayerScreen(
                    key: ValueKey('player-$courseId-$lessonId'),
                    courseId: courseId,
                    lessonId: lessonId,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
