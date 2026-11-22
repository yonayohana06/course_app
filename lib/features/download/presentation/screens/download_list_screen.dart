import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../routing/app_routes.dart';
import '../../../course/domain/entities/course.dart';
import '../../../course/presentation/controllers/course_list_controller.dart';
import '../../domain/entities/download_item.dart';
import '../controllers/download_controller.dart';
import '../widgets/offline_video_card.dart';

class DownloadListScreen extends ConsumerWidget {
  const DownloadListScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    DownloadItem item,
  ) async {
    final confirmed = await AppDialog.confirm(
      context: context,
      title: 'Hapus Video Offline?',
      message:
          'Video "${item.title}" akan dihapus dari penyimpanan perangkat Anda.',
      confirmLabel: 'Ya, Hapus',
      cancelLabel: 'Batal',
      isDestructive: true,
      type: AppDialogType.error,
    );

    if (confirmed) {
      await ref
          .read(downloadListControllerProvider.notifier)
          .deleteDownload(item.lessonId);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Video "${item.title}" berhasil dihapus.'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _confirmDeleteAll(
    BuildContext context,
    WidgetRef ref,
    List<DownloadItem> items,
  ) async {
    final confirmed = await AppDialog.confirm(
      context: context,
      title: 'Hapus Semua Unduhan?',
      message:
          'Seluruh ${items.length} video offline akan dihapus dari penyimpanan perangkat Anda.',
      confirmLabel: 'Ya, Hapus Semua',
      cancelLabel: 'Batal',
      isDestructive: true,
      type: AppDialogType.error,
    );

    if (confirmed) {
      for (final item in items) {
        await ref
            .read(downloadListControllerProvider.notifier)
            .deleteDownload(item.lessonId);
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Seluruh video offline berhasil dihapus.'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final completed = ref.watch(completedDownloadsProvider);
    final active = ref.watch(activeDownloadsProvider);
    final totalBytes = ref.watch(totalDownloadedBytesProvider);
    final coursesAsync = ref.watch(courseListControllerProvider);
    final coursesMap = {
      for (final course in coursesAsync.value ?? <Course>[])
        course.id: course.title,
    };
    final bool isCompact = context.isCompact;
    final bool isCompactH = context.isCompactHeight;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: isCompactH ? 48.0 : kToolbarHeight,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Video Offline', style: AppTypography.heading2),
            Text(
              'Total: ${completed.length} Video Tersimpan',
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textSecondaryLight,
                fontSize: 11,
              ),
            ),
          ],
        ),
        actions: [
          if (completed.length > 1)
            IconButton(
              icon: const Icon(HugeIcons.strokeRoundedDelete02),
              tooltip: 'Hapus Semua Unduhan',
              onPressed: () => _confirmDeleteAll(context, ref, completed),
            ),
        ],
      ),
      body: SafeArea(
        child: completed.isEmpty && active.isEmpty
            ? AppEmptyState(
                icon: HugeIcons.strokeRoundedUnavailable,
                title: 'Belum Ada Video Tersimpan',
                message: 'Unduh video materi kursus agar bisa dipelajari kapan saja tanpa kuota internet.',
                actionLabel: 'Jelajahi Kursus',
                onAction: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutes.courses);
                  }
                },
              )
            : Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppBreakpoints.maxContentWidth,
                  ),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.base,
                      AppSpacing.sm,
                      AppSpacing.base,
                      AppSpacing.xl,
                    ),
                    children: [
                      // Storage & Summary Header Card
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.base),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.05),
                          borderRadius: AppRadius.borderMd,
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(
                                  alpha: 0.12,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                HugeIcons.strokeRoundedCheckmarkCircle02,
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),
                            AppSpacing.horizontalMd,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total: ${completed.length} Video Tersimpan',
                                    style: AppTypography.heading3.copyWith(
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Penyimpanan Terpakai: ${formatFileSize(totalBytes)}',
                                    style: AppTypography.labelSmall.copyWith(
                                      color: AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Active Downloads in Progress
                      if (active.isNotEmpty) ...[
                        AppSpacing.verticalLg,
                        Text(
                          'Sedang Mengunduh (${active.length})',
                          style: AppTypography.heading3.copyWith(fontSize: 14),
                        ),
                        AppSpacing.verticalSm,
                        ...active.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: Card(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadius.borderMd,
                                side: BorderSide(color: context.borderColor),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.bodyMedium
                                                .copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                        Text(
                                          '${item.progressPercentage}%',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        AppSpacing.horizontalXs,
                                        IconButton(
                                          icon: const Icon(
                                            HugeIcons.strokeRoundedCancel01,
                                            size: 18,
                                            color: AppColors.textSecondaryLight,
                                          ),
                                          tooltip: 'Batalkan',
                                          onPressed: () {
                                            ref
                                                .read(
                                                  downloadListControllerProvider
                                                      .notifier,
                                                )
                                                .cancelDownload(item.lessonId);
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: AppRadius.borderFull,
                                      child: LinearProgressIndicator(
                                        value: item.progress > 0
                                            ? item.progress
                                            : null,
                                        minHeight: 6,
                                        backgroundColor: AppColors.primary
                                            .withValues(alpha: 0.1),
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                              AppColors.primary,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],

                      // Completed Offline Videos
                      if (completed.isNotEmpty) ...[
                        AppSpacing.verticalLg,
                        Text(
                          'Daftar Video Offline',
                          style: AppTypography.heading3.copyWith(fontSize: 14),
                        ),
                        AppSpacing.verticalSm,
                        if (isCompact)
                          ...completed.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: OfflineVideoCard(
                                item: item,
                                courseTitle:
                                    item.courseTitle ??
                                    coursesMap[item.courseId] ??
                                    (item.courseId.isNotEmpty
                                        ? 'Kursus ${item.courseId}'
                                        : null),
                                onTap: () {
                                  context.push(
                                    AppRoutes.lessonPlayer(
                                      item.courseId,
                                      item.lessonId,
                                    ),
                                  );
                                },
                                onDelete: () =>
                                    _confirmDelete(context, ref, item),
                              ),
                            ),
                          )
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: AppSpacing.md,
                                  mainAxisSpacing: AppSpacing.md,
                                  mainAxisExtent: 110,
                                ),
                            itemCount: completed.length,
                            itemBuilder: (context, index) {
                              final item = completed[index];
                              return OfflineVideoCard(
                                item: item,
                                courseTitle:
                                    item.courseTitle ??
                                    coursesMap[item.courseId] ??
                                    (item.courseId.isNotEmpty
                                        ? 'Kursus ${item.courseId}'
                                        : null),
                                onTap: () {
                                  context.push(
                                    AppRoutes.lessonPlayer(
                                      item.courseId,
                                      item.lessonId,
                                    ),
                                  );
                                },
                                onDelete: () =>
                                    _confirmDelete(context, ref, item),
                              );
                            },
                          ),
                      ],
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
