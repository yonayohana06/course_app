import 'package:material_ui/material_ui.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/entities/download_item.dart';
import '../controllers/download_controller.dart';

class OfflineVideoCard extends StatelessWidget {
  final DownloadItem item;
  final String? courseTitle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const OfflineVideoCard({
    super.key,
    required this.item,
    this.courseTitle,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final String? effectiveCourseTitle =
        (courseTitle != null && courseTitle!.isNotEmpty)
        ? courseTitle
        : (item.courseTitle != null && item.courseTitle!.isNotEmpty)
        ? item.courseTitle
        : (item.courseId.isNotEmpty ? 'Kursus: ${item.courseId}' : null);
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.borderMd,
        side: BorderSide(color: context.borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Thumbnail & Play Button Overlay
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: AppRadius.borderSm,
                ),
                child: const Center(
                  child: Icon(
                    HugeIcons.strokeRoundedPlayCircle,
                    color: AppColors.primary,
                    size: 32,
                  ),
                ),
              ),
              AppSpacing.horizontalMd,

              // Lesson Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (effectiveCourseTitle != null) ...[
                      Row(
                        children: [
                          const Icon(
                            HugeIcons.strokeRoundedCourse,
                            size: 13,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              effectiveCourseTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                    ],
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.heading3.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    AppSpacing.verticalXs,
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.xs,
                      children: [
                        // Offline Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.12),
                            borderRadius: AppRadius.borderXs,
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                HugeIcons.strokeRoundedCheckmarkCircle02,
                                size: 12,
                                color: AppColors.success,
                              ),
                              SizedBox(width: 3),
                              Text(
                                'Offline',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.success,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (item.totalBytes > 0) ...[
                          const Text(
                            '•',
                            style: TextStyle(
                              color: AppColors.textSecondaryLight,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            formatFileSize(item.totalBytes),
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Delete Action Button
              IconButton(
                icon: const Icon(
                  HugeIcons.strokeRoundedDelete02,
                  color: AppColors.error,
                  size: 22,
                ),
                tooltip: 'Hapus Unduhan',
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
