import 'package:material_ui/material_ui.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/entities/course.dart';

class CourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback onTap;

  const CourseCard({super.key, required this.course, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool isCompactH = context.isCompactHeight;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.borderLg,
        side: BorderSide(color: context.borderColor),
      ),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail with gradient overlay & badges
            Stack(
              children: [
                isCompactH
                    ? SizedBox(
                        height: 125,
                        width: double.infinity,
                        child: course.thumbnailUrl.isNotEmpty
                            ? Image.network(
                                course.thumbnailUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    _buildPlaceholder(),
                              )
                            : _buildPlaceholder(),
                      )
                    : AspectRatio(
                        aspectRatio: 16 / 9,
                        child: course.thumbnailUrl.isNotEmpty
                            ? Image.network(
                                course.thumbnailUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    _buildPlaceholder(),
                              )
                            : _buildPlaceholder(),
                      ),
                Positioned(
                  top: isCompactH ? AppSpacing.sm : AppSpacing.md,
                  left: isCompactH ? AppSpacing.sm : AppSpacing.md,
                  child: AppBadge(
                    label: course.category,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.9),
                    textColor: Colors.white,
                    borderRadius: AppRadius.borderFull,
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompactH ? AppSpacing.sm : AppSpacing.md,
                      vertical: AppSpacing.xxs,
                    ),
                  ),
                ),
                Positioned(
                  top: isCompactH ? AppSpacing.sm : AppSpacing.md,
                  right: isCompactH ? AppSpacing.sm : AppSpacing.md,
                  child: AppBadge(
                    label: course.rating.toStringAsFixed(1),
                    icon: HugeIcons.strokeRoundedStar,
                    backgroundColor: Colors.black.withValues(alpha: 0.7),
                    textColor: AppColors.warning,
                    borderRadius: AppRadius.borderFull,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xxs,
                    ),
                  ),
                ),
              ],
            ),
            // Content
            Padding(
              padding: isCompactH
                  ? const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      AppSpacing.sm,
                    )
                  : AppSpacing.paddingCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: isCompactH
                        ? AppTypography.heading3.copyWith(fontSize: 15)
                        : AppTypography.heading3,
                  ),
                  SizedBox(
                    height: isCompactH ? AppSpacing.xxs : AppSpacing.xs,
                  ),
                  Text(
                    course.tagline,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall,
                  ),
                  SizedBox(
                    height: isCompactH ? AppSpacing.xs : AppSpacing.sm,
                  ),
                  Divider(height: 1, color: context.borderColor),
                  SizedBox(
                    height: isCompactH ? AppSpacing.xs : AppSpacing.sm,
                  ),
                  // Metadata row: Instructor, lessons, duration
                  Row(
                    children: [
                      CircleAvatar(
                        radius: isCompactH ? 10 : 12,
                        backgroundColor: AppColors.primary.withValues(
                          alpha: 0.1,
                        ),
                        child: Text(
                          course.instructor.name.isNotEmpty
                              ? course.instructor.name[0]
                              : '?',
                          style: (isCompactH
                                  ? AppTypography.labelSmall
                                      .copyWith(fontSize: 10)
                                  : AppTypography.labelSmall)
                              .copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: isCompactH ? AppSpacing.xs : AppSpacing.sm,
                      ),
                      Expanded(
                        child: Text(
                          course.instructor.name,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMedium,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            HugeIcons.strokeRoundedPlayCircle,
                            size: 14,
                            color: AppColors.textSecondaryLight,
                          ),
                          AppSpacing.horizontalXxs,
                          Text(
                            '${course.lessonsCount} materi',
                            style: AppTypography.labelSmall,
                          ),
                          SizedBox(
                            width: isCompactH ? AppSpacing.xs : AppSpacing.sm,
                          ),
                          const Icon(
                            HugeIcons.strokeRoundedClock01,
                            size: 14,
                            color: AppColors.textSecondaryLight,
                          ),
                          AppSpacing.horizontalXxs,
                          Text(
                            course.totalDuration,
                            style: AppTypography.labelSmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFFE2E8F0),
      child: const Center(
        child: Icon(
          HugeIcons.strokeRoundedCourse,
          size: 48,
          color: Color(0xFF94A3B8),
        ),
      ),
    );
  }
}
