import 'package:material_ui/material_ui.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/entities/playback_checkpoint.dart';

class ResumePlaybackBanner extends StatelessWidget {
  final PlaybackCheckpoint checkpoint;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onDismiss;

  const ResumePlaybackBanner({
    super.key,
    required this.checkpoint,
    required this.onResume,
    required this.onRestart,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: const Color(
          0xE60F172A,
        ), // Dark slate overlay (always contrasty over video)
        borderRadius: AppRadius.borderMd,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                HugeIcons.strokeRoundedTime04,
                color: AppColors.primaryLight,
                size: 18,
              ),
              AppSpacing.horizontalXs,
              Expanded(
                child: Text(
                  'Lanjutkan dari ${checkpoint.formattedPosition}?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                key: const Key('resume_playback_banner_close'),
                icon: const Icon(
                  HugeIcons.strokeRoundedCancel01,
                  size: 16,
                  color: Colors.white60,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                onPressed: onDismiss,
                tooltip: 'Tutup',
              ),
            ],
          ),
          AppSpacing.verticalXs,
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Secondary button: Dari Awal
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white70,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onRestart,
                child: const Text(
                  'Dari Awal',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(width: 8),
              // Primary button: Lanjutkan
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.borderSm,
                  ),
                  elevation: 0,
                ),
                onPressed: onResume,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(HugeIcons.strokeRoundedPlay, size: 16),
                    SizedBox(width: 2),
                    Text(
                      'Lanjutkan',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
