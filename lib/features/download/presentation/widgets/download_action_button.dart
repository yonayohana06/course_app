import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';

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
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 600),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (bottomSheetContext) {
        final bool isCompactH = bottomSheetContext.isCompactHeight;

        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.base),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        HugeIcons.strokeRoundedCheckmarkCircle02,
                        color: AppColors.success,
                        size: 24,
                      ),
                      AppSpacing.horizontalSm,
                      const Expanded(
                        child: Text(
                          'Kelola Video Terunduh',
                          style: AppTypography.heading3,
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.verticalSm,
                  Text(
                    'Video "${lesson.title}" tersimpan offline di perangkat Anda dan siap diputar tanpa kuota internet.',
                    style: AppTypography.bodyMedium,
                  ),
                  SizedBox(height: isCompactH ? AppSpacing.md : AppSpacing.lg),
                  if (isCompactH)
                    Row(
                      children: [
                        Expanded(
                          child: AppButton.outline(
                            label: 'Tutup',
                            onPressed: () =>
                                Navigator.of(bottomSheetContext).pop(),
                          ),
                        ),
                        AppSpacing.horizontalMd,
                        Expanded(
                          child: AppButton.danger(
                            label: 'Hapus Unduhan',
                            icon: HugeIcons.strokeRoundedDelete02,
                            onPressed: () async {
                              Navigator.of(bottomSheetContext).pop();
                              await _showDeleteDialog(context, ref);
                            },
                          ),
                        ),
                      ],
                    )
                  else ...[
                    AppButton.danger(
                      label: 'Hapus Unduhan',
                      icon: HugeIcons.strokeRoundedDelete02,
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showDeleteDialog(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await AppDialog.confirm(
      context: context,
      title: 'Hapus Video Offline?',
      message:
          'Video "${lesson.title}" akan dihapus dari penyimpanan perangkat Anda. Anda perlu mengunduhnya kembali jika ingin menonton secara offline.',
      confirmLabel: 'Ya, Hapus',
      cancelLabel: 'Batal',
      isDestructive: true,
      type: AppDialogType.error,
    );

    if (confirmed) {
      await ref
          .read(downloadListControllerProvider.notifier)
          .deleteDownload(lesson.id);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  HugeIcons.strokeRoundedCheckmarkCircle02,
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
            backgroundColor: context.isDarkMode
                ? AppColors.surfaceDark
                : AppColors.textPrimaryLight,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _showCancelConfirmation(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final bool confirmed = await AppDialog.confirm(
      context: context,
      title: 'Batalkan Unduhan?',
      message: 'Apakah Anda ingin membatalkan unduhan "${lesson.title}"?',
      confirmLabel: 'Ya, Batalkan',
      cancelLabel: 'Lanjutkan',
      isDestructive: true,
      type: AppDialogType.warning,
    );

    if (confirmed) {
      await ref
          .read(downloadListControllerProvider.notifier)
          .cancelDownload(lesson.id);
    }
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
            key: ValueKey('download_btn_downloading_${lesson.id}'),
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
            key: ValueKey('download_btn_completed_${lesson.id}'),
            icon: const Icon(
              HugeIcons.strokeRoundedCloudSavingDone01,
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
            key: ValueKey('download_btn_failed_${lesson.id}'),
            icon: const Icon(
              HugeIcons.strokeRoundedRefresh,
              color: AppColors.error,
            ),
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
            key: ValueKey('download_btn_not_downloaded_${lesson.id}'),
            icon: const Icon(HugeIcons.strokeRoundedCloudDownload),
            onPressed: () => ref
                .read(downloadListControllerProvider.notifier)
                .startDownload(lesson),
          ),
        );
    }
  }
}
