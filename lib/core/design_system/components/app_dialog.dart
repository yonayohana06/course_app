import 'package:material_ui/material_ui.dart';
import 'package:hugeicons/hugeicons.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import '../extensions/theme_extensions.dart';
import 'app_button.dart';

/// Semantic dialog types with matching themed icon representations.
enum AppDialogType { info, warning, error, success }

/// A clean, accessible, and responsive dialog component consistent with
/// the application's design system.
///
/// Can be instantiated directly as a [Widget] or triggered using static helpers:
/// - [AppDialog.confirm]: Two-action modal returning [Future<bool>].
/// - [AppDialog.alert]: Single-action acknowledgment dialog returning [Future<void>].
class AppDialog extends StatelessWidget {
  final Widget? icon;
  final String title;
  final String message;
  final Widget? content;
  final String confirmLabel;
  final String? cancelLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final bool isDestructive;
  final AppDialogType type;
  final Axis actionsAxis;

  const AppDialog({
    super.key,
    this.icon,
    required this.title,
    required this.message,
    this.content,
    this.confirmLabel = 'OK',
    this.cancelLabel,
    this.onConfirm,
    this.onCancel,
    this.isDestructive = false,
    this.type = AppDialogType.info,
    this.actionsAxis = Axis.horizontal,
  });

  /// Displays an interactive confirmation dialog and returns true if confirmed, false otherwise.
  static Future<bool> confirm({
    required BuildContext context,
    required String title,
    required String message,
    Widget? icon,
    Widget? content,
    String confirmLabel = 'Konfirmasi',
    String cancelLabel = 'Batal',
    bool isDestructive = false,
    AppDialogType type = AppDialogType.info,
    Axis actionsAxis = Axis.horizontal,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AppDialog(
        icon: icon,
        title: title,
        message: message,
        content: content,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        isDestructive: isDestructive,
        type: type,
        actionsAxis: actionsAxis,
        onConfirm: () => Navigator.of(dialogCtx).pop(true),
        onCancel: () => Navigator.of(dialogCtx).pop(false),
      ),
    );
    return result ?? false;
  }

  /// Displays an acknowledgment alert dialog with a single confirm button.
  static Future<void> alert({
    required BuildContext context,
    required String title,
    required String message,
    Widget? icon,
    Widget? content,
    String buttonLabel = 'Mengerti',
    AppDialogType type = AppDialogType.info,
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogCtx) => AppDialog(
        icon: icon,
        title: title,
        message: message,
        content: content,
        confirmLabel: buttonLabel,
        cancelLabel: null,
        type: type,
        onConfirm: () => Navigator.of(dialogCtx).pop(),
      ),
    );
  }

  Widget _buildDefaultIcon() {
    IconData iconData;
    Color iconColor;
    Color bgColor;

    if (isDestructive || type == AppDialogType.error) {
      iconData = HugeIcons.strokeRoundedAlertCircle;
      iconColor = AppColors.error;
      bgColor = AppColors.error.withValues(alpha: 0.12);
    } else {
      switch (type) {
        case AppDialogType.warning:
          iconData = HugeIcons.strokeRoundedAlert02;
          iconColor = const Color(0xFFD97706); // Amber 600
          bgColor = const Color(0xFFFEF3C7); // Amber 100
          break;
        case AppDialogType.success:
          iconData = HugeIcons.strokeRoundedCheckmarkCircle02;
          iconColor = AppColors.success;
          bgColor = AppColors.success.withValues(alpha: 0.12);
          break;
        case AppDialogType.info:
        default:
          iconData = HugeIcons.strokeRoundedInformationCircle;
          iconColor = AppColors.primary;
          bgColor = AppColors.primary.withValues(alpha: 0.12);
          break;
      }
    }

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
      child: Center(child: Icon(iconData, size: 28, color: iconColor)),
    );
  }

  Widget _buildActions(BuildContext context) {
    if (cancelLabel != null) {
      if (actionsAxis == Axis.vertical) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            isDestructive
                ? AppButton.danger(
                    label: confirmLabel,
                    isFullWidth: true,
                    onPressed:
                        onConfirm ?? () => Navigator.of(context).pop(true),
                  )
                : AppButton(
                    label: confirmLabel,
                    isFullWidth: true,
                    onPressed:
                        onConfirm ?? () => Navigator.of(context).pop(true),
                  ),
            AppSpacing.verticalSm,
            AppButton.outline(
              label: cancelLabel!,
              isFullWidth: true,
              onPressed: onCancel ?? () => Navigator.of(context).pop(false),
            ),
          ],
        );
      }

      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: AppButton.outline(
                label: cancelLabel!,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md,
                ),
                onPressed: onCancel ?? () => Navigator.of(context).pop(false),
              ),
            ),
            AppSpacing.horizontalMd,
            Expanded(
              child: isDestructive
                  ? AppButton.danger(
                      label: confirmLabel,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      onPressed:
                          onConfirm ?? () => Navigator.of(context).pop(true),
                    )
                  : AppButton(
                      label: confirmLabel,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      onPressed:
                          onConfirm ?? () => Navigator.of(context).pop(true),
                    ),
            ),
          ],
        ),
      );
    }

    return isDestructive
        ? AppButton.danger(
            label: confirmLabel,
            isFullWidth: true,
            onPressed: onConfirm ?? () => Navigator.of(context).pop(true),
          )
        : AppButton(
            label: confirmLabel,
            isFullWidth: true,
            onPressed: onConfirm ?? () => Navigator.of(context).pop(true),
          );
  }

  @override
  Widget build(BuildContext context) {
    final Widget effectiveIcon = icon ?? _buildDefaultIcon();

    return Dialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.borderXl),
      backgroundColor: context.cardColor,
      elevation: 6,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: AppSpacing.paddingDialog,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: effectiveIcon),
              AppSpacing.verticalMd,
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.heading3,
              ),
              AppSpacing.verticalSm,
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: context.textSecondaryColor,
                  height: 1.4,
                ),
              ),
              if (content != null) ...[AppSpacing.verticalMd, content!],
              AppSpacing.verticalXl,
              _buildActions(context),
            ],
          ),
        ),
      ),
    );
  }
}
