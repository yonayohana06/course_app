import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/error/failure.dart';
import '../../../../routing/app_routes.dart';
import '../../../download/presentation/controllers/download_controller.dart';
import '../controllers/course_list_controller.dart';
import '../widgets/course_card.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/error_state_view.dart';

class CourseListScreen extends ConsumerStatefulWidget {
  const CourseListScreen({super.key});

  @override
  ConsumerState<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends ConsumerState<CourseListScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(searchQueryProvider),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coursesAsync = ref.watch(courseListControllerProvider);
    final filteredCoursesAsync = ref.watch(filteredCourseListProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final bool isCompactH = context.isCompactHeight;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: NestedScrollView(
          floatHeaderSlivers: true,
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return <Widget>[
              SliverAppBar(
                floating: true,
                snap: true,
                pinned: false,
                forceElevated: innerBoxIsScrolled,
                toolbarHeight: isCompactH ? 48.0 : kToolbarHeight,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'E-Learning Platform',
                      style: AppTypography.heading2,
                    ),
                    if (!isCompactH)
                      Text(
                        'Tingkatkan skill engineering Anda',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                  ],
                ),
                actions: [
                  Consumer(
                    builder: (context, ref, child) {
                      final activeDownloadsCount = ref
                          .watch(activeDownloadsProvider)
                          .length;
                      const iconWidget = Icon(
                        HugeIcons.strokeRoundedDownloadSquare02,
                      );

                      return IconButton(
                        icon: activeDownloadsCount > 0
                            ? Badge(
                                label: Text('$activeDownloadsCount'),
                                backgroundColor: AppColors.primary,
                                child: iconWidget,
                              )
                            : iconWidget,
                        tooltip: 'Video Offline',
                        onPressed: () {
                          context.push(AppRoutes.downloads);
                        },
                      );
                    },
                  ),
                ],
              ),
            ];
          },
          body: coursesAsync.when(
            loading: () =>
                const AppLoadingIndicator(message: 'Memuat daftar kursus...'),
            error: (err, stack) {
              final message = err is Failure
                  ? err.message
                  : err.toString().replaceAll('Exception: ', '');
              return ErrorStateView(
                message: message,
                onRetry: () {
                  ref.read(courseListControllerProvider.notifier).refresh();
                },
              );
            },
            data: (allCourses) {
              if (allCourses.isEmpty) {
                return EmptyStateView(
                  onAction: () =>
                      ref.read(courseListControllerProvider.notifier).refresh(),
                  actionLabel: 'Muat Ulang',
                );
              }

              final categories = [
                'Semua',
                ...{for (final c in allCourses) c.category},
              ];

              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppBreakpoints.maxContentWidth,
                  ),
                  child: Column(
                    children: [
                      // Search bar with Design System Component
                      AppSearchField(
                        controller: _searchController,
                        hintText: 'Cari kursus atau instruktur...',
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.base,
                          AppSpacing.sm,
                          AppSpacing.base,
                          AppSpacing.sm,
                        ),
                        onChanged: (val) {
                          ref.read(searchQueryProvider.notifier).setQuery(val);
                        },
                        onClear: () {
                          ref.read(searchQueryProvider.notifier).setQuery('');
                        },
                      ),

                      // Category chips with AppBadge
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.base,
                          ),
                          itemCount: categories.length,
                          separatorBuilder: (context, index) =>
                              AppSpacing.horizontalSm,
                          itemBuilder: (context, index) {
                            final cat = categories[index];
                            final isSelected = cat == selectedCategory;
                            return AppBadge.category(
                              label: cat,
                              isSelected: isSelected,
                              onTap: () {
                                ref
                                    .read(selectedCategoryProvider.notifier)
                                    .setCategory(cat);
                              },
                            );
                          },
                        ),
                      ),

                      AppSpacing.verticalSm,

                      // Filtered list or empty filter message
                      Expanded(
                        child: filteredCoursesAsync.when(
                          loading: () => const AppLoadingIndicator(),
                          error: (err, _) => ErrorStateView(
                            message: err.toString(),
                            onRetry: () => ref
                                .read(courseListControllerProvider.notifier)
                                .refresh(),
                          ),
                          data: (filteredList) {
                            if (filteredList.isEmpty) {
                              return EmptyStateView(
                                title: 'Tidak ada kursus yang cocok',
                                message: 'Coba ubah kata kunci pencarian atau kategori filter.',
                                icon: HugeIcons.strokeRoundedSearch01,
                                onAction: () {
                                  ref
                                      .read(selectedCategoryProvider.notifier)
                                      .setCategory('Semua');
                                  ref
                                      .read(searchQueryProvider.notifier)
                                      .setQuery('');
                                  _searchController.clear();
                                },
                                actionLabel: 'Reset Filter',
                              );
                            }

                            final bool isCompact = context.isCompact;

                            return RefreshIndicator(
                              onRefresh: () => ref
                                  .read(courseListControllerProvider.notifier)
                                  .refresh(),
                              child: isCompact
                                  ? ListView.separated(
                                      padding: const EdgeInsets.fromLTRB(
                                        AppSpacing.base,
                                        AppSpacing.sm,
                                        AppSpacing.base,
                                        AppSpacing.xl,
                                      ),
                                      itemCount: filteredList.length,
                                      separatorBuilder: (context, index) =>
                                          AppSpacing.verticalBase,
                                      itemBuilder: (context, index) {
                                        final course = filteredList[index];
                                        return CourseCard(
                                          course: course,
                                          onTap: () {
                                            context.go(
                                              AppRoutes.courseDetail(course.id),
                                            );
                                          },
                                        );
                                      },
                                    )
                                  : GridView.builder(
                                      padding: const EdgeInsets.fromLTRB(
                                        AppSpacing.base,
                                        AppSpacing.sm,
                                        AppSpacing.base,
                                        AppSpacing.xl,
                                      ),
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount:
                                                context.courseGridColumns,
                                            crossAxisSpacing: AppSpacing.base,
                                            mainAxisSpacing: AppSpacing.base,
                                            mainAxisExtent: 420,
                                          ),
                                      itemCount: filteredList.length,
                                      itemBuilder: (context, index) {
                                        final course = filteredList[index];
                                        return CourseCard(
                                          course: course,
                                          onTap: () {
                                            context.go(
                                              AppRoutes.courseDetail(course.id),
                                            );
                                          },
                                        );
                                      },
                                    ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
