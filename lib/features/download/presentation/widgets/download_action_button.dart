import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../course/domain/entities/lesson.dart';
import '../../domain/entities/download_item.dart';
import '../controllers/download_controller.dart';

class DownloadActionButton extends ConsumerWidget {
  final Lesson lesson;
  final bool isCompact;

  const DownloadActionButton({
    super.key,
    required this.lesson,
    this.isCompact = false,
  });

  void _showDeleteConfirmation(
    BuildContext context,
    WidgetRef ref,
    DownloadItem? item,
  ) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.base),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.offline_pin_rounded,
                      color: AppColors.success,
                      size: 24,
                    ),
                    AppSpacing.horizontalSm,
                    Text(
                      'Kelola Video Terunduh',
                      style: AppTypography.heading3,
                    ),
                  ],
                ),
                AppSpacing.verticalSm,
                Text(
                  'Video "${lesson.title}" tersimpan offline di perangkat Anda dan siap diputar tanpa kuota internet.',
                  style: AppTypography.bodyMedium,
                ),
                if (item?.localPath != null) ...[
                  AppSpacing.verticalSm,
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: AppRadius.borderSm,
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lokasi Berkas:',
                          style: AppTypography.labelSmall.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        SelectableText(
                          item!.localPath!,
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textSecondaryLight,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                AppSpacing.verticalLg,
                AppButton.danger(
                  label: 'Hapus Unduhan',
                  icon: Icons.delete_outline_rounded,
                  onPressed: () async {
                    Navigator.of(bottomSheetContext).pop();
                    await _showDeleteDialog(context, ref);
                  },
                ),
                AppSpacing.verticalSm,
                AppButton.outline(
                  label: 'Tutup',
                  onPressed: () => Navigator.of(bottomSheetContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showDeleteDialog(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        icon: const Icon(
          Icons.delete_forever_rounded,
          color: AppColors.error,
          size: 40,
        ),
        title: const Text('Hapus Video Offline?'),
        content: Text(
          'Video "${lesson.title}" akan dihapus dari penyimpanan perangkat Anda. Anda perlu mengunduhnya kembali jika ingin menonton secara offline.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref
          .read(downloadListControllerProvider.notifier)
          .deleteDownload(lesson.id);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                AppSpacing.horizontalSm,
                Expanded(
                  child: Text(
                    'Video "${lesson.title}" berhasil dihapus dari perangkat.',
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.textPrimaryLight,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _showCancelConfirmation(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan Unduhan?'),
        content: Text(
          'Apakah Anda ingin membatalkan unduhan "${lesson.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Lanjutkan Unduh'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref
                  .read(downloadListControllerProvider.notifier)
                  .cancelDownload(lesson.id);
            },
            child: const Text(
              'Ya, Batalkan',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadItem = ref.watch(lessonDownloadStateProvider(lesson.id));
    final status = downloadItem?.status ?? DownloadStatus.notDownloaded;

    switch (status) {
      case DownloadStatus.downloading:
        final progress = downloadItem?.progress ?? 0.0;
        final percentage = downloadItem?.progressPercentage ?? 0;
        return Tooltip(
          message: 'Mengunduh ($percentage%). Ketuk untuk membatalkan.',
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.full),
            onTap: () => _showCancelConfirmation(context, ref),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: SizedBox(
                width: 36,
                height: 36,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: progress > 0 ? progress : null,
                      strokeWidth: 3,
                      color: AppColors.primary,
                      backgroundColor: AppColors.primary.withValues(
                        alpha: 0.15,
                      ),
                    ),
                    Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

      case DownloadStatus.completed:
        return Tooltip(
          message: 'Tersimpan Offline. Ketuk untuk opsi.',
          child: IconButton(
            icon: const Icon(
              Icons.download_done_rounded,
              color: AppColors.secondary,
            ),
            onPressed: () =>
                _showDeleteConfirmation(context, ref, downloadItem),
          ),
        );

      case DownloadStatus.failed:
        return Tooltip(
          message:
              'Unduhan gagal: ${downloadItem?.errorMessage ?? ""}. Ketuk untuk mengulang.',
          child: IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.error),
            onPressed: () => ref
                .read(downloadListControllerProvider.notifier)
                .startDownload(lesson),
          ),
        );

      case DownloadStatus.notDownloaded:
      case DownloadStatus.paused:
        return Tooltip(
          message: 'Unduh video untuk ditonton offline',
          child: IconButton(
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () => ref
                .read(downloadListControllerProvider.notifier)
                .startDownload(lesson),
          ),
        );
    }
  }
}
