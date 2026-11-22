import 'package:material_ui/material_ui.dart';
import 'package:hugeicons/hugeicons.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import '../extensions/theme_extensions.dart';

class AppSearchField extends StatefulWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final bool autofocus;
  final EdgeInsetsGeometry padding;

  const AppSearchField({
    super.key,
    this.controller,
    this.hintText = 'Cari kursus, materi, atau topik...',
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.autofocus = false,
    this.padding = EdgeInsets.zero,
  });

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final TextEditingController _controller;
  bool _isInternalController = false;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _controller = TextEditingController();
      _isInternalController = true;
    } else {
      _controller = widget.controller!;
    }
    _hasText = _controller.text.isNotEmpty;
    _controller.addListener(_handleControllerChange);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChange);
    if (_isInternalController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _handleControllerChange() {
    final hasText = _controller.text.isNotEmpty;
    if (hasText != _hasText) {
      setState(() {
        _hasText = hasText;
      });
    }
  }

  void _handleClear() {
    _controller.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.padding,
      child: TextField(
        key: const Key('app_search_field_input'),
        controller: _controller,
        autofocus: widget.autofocus,
        style: AppTypography.bodyMedium.copyWith(
          color: context.textPrimaryColor,
        ),
        textInputAction: TextInputAction.search,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: AppTypography.bodyMedium.copyWith(
            color: context.textSecondaryColor.withValues(alpha: 0.7),
          ),
          prefixIcon: Icon(
            HugeIcons.strokeRoundedSearch01,
            key: const Key('app_search_field_prefix_icon'),
            color: context.textSecondaryColor,
            size: 20,
          ),
          suffixIcon: _hasText
              ? IconButton(
                  key: const Key('app_search_field_clear'),
                  icon: Icon(
                    HugeIcons.strokeRoundedCancel01,
                    size: 18,
                    color: context.textSecondaryColor,
                  ),
                  onPressed: _handleClear,
                  tooltip: 'Hapus pencarian',
                )
              : null,
          filled: true,
          fillColor: context.surfaceColor,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base,
            vertical: AppSpacing.md,
          ),
          border: OutlineInputBorder(
            borderRadius: AppRadius.borderMd,
            borderSide: BorderSide(color: context.borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.borderMd,
            borderSide: BorderSide(color: context.borderColor),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: AppRadius.borderMd,
            borderSide: BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}
