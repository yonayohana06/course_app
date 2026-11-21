import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:course_app/core/design_system/design_system.dart';
import 'package:course_app/core/theme/app_theme.dart';

void main() {
  group('AppTheme Tests', () {
    test('lightTheme has proper light configuration', () {
      final theme = AppTheme.lightTheme;
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, AppColors.backgroundLight);
      expect(theme.colorScheme.surface, AppColors.surfaceLight);
      expect(theme.colorScheme.onSurface, AppColors.textPrimaryLight);
      expect(theme.cardTheme.color, AppColors.cardLight);
    });

    test('darkTheme has proper dark configuration with dark tokens', () {
      final theme = AppTheme.darkTheme;
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppColors.backgroundDark);
      expect(theme.colorScheme.surface, AppColors.surfaceDark);
      expect(theme.colorScheme.onSurface, AppColors.textPrimaryDark);
      expect(theme.colorScheme.onSurfaceVariant, AppColors.textSecondaryDark);
      expect(theme.colorScheme.outline, AppColors.borderDark);
      expect(theme.cardTheme.color, AppColors.cardDark);
      expect(theme.appBarTheme.backgroundColor, AppColors.backgroundDark);
      expect(theme.dialogTheme.backgroundColor, AppColors.cardDark);
      expect(theme.bottomSheetTheme.backgroundColor, AppColors.cardDark);
    });
  });
}
