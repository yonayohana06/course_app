import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:course_app/core/design_system/design_system.dart';
import 'package:course_app/core/theme/app_theme.dart';

void main() {
  group('BuildContextThemeX Extension Tests', () {
    testWidgets('resolves light theme tokens when brightness is light', (
      tester,
    ) async {
      late BuildContext capturedContext;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(capturedContext.isDarkMode, isFalse);
      expect(capturedContext.backgroundColor, AppColors.backgroundLight);
      expect(capturedContext.surfaceColor, AppColors.surfaceLight);
      expect(capturedContext.cardColor, AppColors.cardLight);
      expect(capturedContext.borderColor, AppColors.borderLight);
      expect(capturedContext.textPrimaryColor, AppColors.textPrimaryLight);
      expect(capturedContext.textSecondaryColor, AppColors.textSecondaryLight);
      expect(capturedContext.textMutedColor, AppColors.textMutedLight);
    });

    testWidgets('resolves dark theme tokens when brightness is dark', (
      tester,
    ) async {
      late BuildContext capturedContext;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(capturedContext.isDarkMode, isTrue);
      expect(capturedContext.backgroundColor, AppColors.backgroundDark);
      expect(capturedContext.surfaceColor, AppColors.surfaceDark);
      expect(capturedContext.cardColor, AppColors.cardDark);
      expect(capturedContext.borderColor, AppColors.borderDark);
      expect(capturedContext.textPrimaryColor, AppColors.textPrimaryDark);
      expect(capturedContext.textSecondaryColor, AppColors.textSecondaryDark);
      expect(capturedContext.textMutedColor, AppColors.textMutedDark);
    });
  });
}
