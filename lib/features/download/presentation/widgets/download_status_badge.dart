import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../../core/design_system/design_system.dart';
import '../../domain/entities/download_item.dart';
import '../controllers/download_controller.dart';

class DownloadStatusBadge extends ConsumerWidget {
  final String lessonId;

  const DownloadStatusBadge({
    super.key,
    required this.lessonId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadItem = ref.watch(lessonDownloadStateProvider(lessonId));
    if (downloadItem == null ||
        downloadItem.status == DownloadStatus.notDownloaded) {
      return const SizedBox.shrink();
    }

    if (downloadItem.status == DownloadStatus.downloading) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.xs),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 10,
              height: 10,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.primary),
            ),
            const SizedBox(width: 4),
            Text(
              '${downloadItem.progressPercentage}%',
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    if (downloadItem.status == DownloadStatus.completed) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.xs),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(HugeIcons.strokeRoundedCheckmarkCircle02,
                size: 12, color: AppColors.success),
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
      );
    }

    return const SizedBox.shrink();
  }
}
