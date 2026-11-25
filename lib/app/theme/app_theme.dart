import 'package:material_ui/material_ui.dart';

import '../../core/design_system/tokens.dart';
import 'app_colors.dart';

/// Serene Nest base theme. Typography uses Plus Jakarta Sans when the font is
/// bundled, falling back to the platform font otherwise.
abstract final class AppTheme {
  static const String fontFamily = 'Plus Jakarta Sans';

  static ThemeData light() {
    final colorScheme = const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      secondaryContainer: AppColors.secondaryContainer,
      onSecondaryContainer: AppColors.onSecondaryContainer,
      tertiary: AppColors.tertiary,
      onTertiary: AppColors.onTertiary,
      tertiaryContainer: AppColors.tertiaryContainer,
      onTertiaryContainer: AppColors.onTertiaryContainer,
      error: AppColors.error,
      onError: AppColors.onError,
      errorContainer: AppColors.errorContainer,
      onErrorContainer: AppColors.onErrorContainer,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      onSurfaceVariant: AppColors.onSurfaceVariant,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineVariant,
      surfaceContainerLowest: AppColors.surfaceContainerLowest,
      surfaceContainerLow: AppColors.surfaceContainerLow,
      surfaceContainer: AppColors.surfaceContainer,
      surfaceContainerHigh: AppColors.surfaceContainerHigh,
      surfaceContainerHighest: AppColors.surfaceContainerHighest,
      inverseSurface: AppColors.inverseSurface,
      onInverseSurface: AppColors.inverseOnSurface,
      inversePrimary: AppColors.inversePrimary,
      surfaceTint: AppColors.surfaceTint,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.surface,
      canvasColor: AppColors.surface,
      fontFamily: fontFamily,
    );

    final textTheme = base.textTheme.copyWith(
      headlineLarge: const TextStyle(
        fontSize: 36,
        height: 48 / 36,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.72,
        color: AppColors.onSurface,
      ),
      headlineMedium: const TextStyle(
        fontSize: 28,
        height: 38 / 28,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.28,
        color: AppColors.onSurface,
      ),
      headlineSmall: const TextStyle(
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      ),
      bodyLarge: const TextStyle(
        fontSize: 18,
        height: 28 / 18,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurface,
      ),
      bodyMedium: const TextStyle(
        fontSize: 16,
        height: 26 / 16,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurface,
      ),
      bodySmall: const TextStyle(
        fontSize: 14,
        height: 22 / 14,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurfaceVariant,
      ),
      labelLarge: const TextStyle(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      ),
      labelMedium: const TextStyle(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      ),
    );

    return base.copyWith(
      textTheme: textTheme,
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              backgroundColor: AppColors.primaryContainer,
              foregroundColor: AppColors.onPrimary,
              disabledBackgroundColor: AppColors.surfaceContainerHigh,
              disabledForegroundColor: AppColors.onSurfaceVariant,
              minimumSize: const Size.fromHeight(AppSizes.actionHeight),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
              ),
              textStyle: textTheme.labelLarge,
              tapTargetSize: MaterialTapTargetSize.padded,
            ).copyWith(
              side: _focusOutline(focusColor: AppColors.primary),
              overlayColor: _buttonOverlay(
                AppColors.onPrimary,
                focusAlpha: 0.06,
              ),
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              backgroundColor: AppColors.secondaryContainer,
              foregroundColor: AppColors.onSecondaryContainer,
              disabledBackgroundColor: AppColors.surfaceContainerHigh,
              disabledForegroundColor: AppColors.onSurfaceVariant,
              minimumSize: const Size.fromHeight(AppSizes.actionHeight),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
              ),
              textStyle: textTheme.labelLarge,
              tapTargetSize: MaterialTapTargetSize.padded,
            ).copyWith(
              side: _focusOutline(
                baseSide: const BorderSide(
                  color: AppColors.onSecondaryContainer,
                  width: 1.5,
                ),
              ),
              overlayColor: _buttonOverlay(AppColors.onSecondaryContainer),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style:
            TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              disabledForegroundColor: AppColors.onSurfaceVariant,
              minimumSize: const Size.fromHeight(AppSizes.actionHeight),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
              ),
              textStyle: textTheme.labelLarge,
              tapTargetSize: MaterialTapTargetSize.padded,
            ).copyWith(
              side: _focusOutline(),
              overlayColor: _buttonOverlay(AppColors.primary),
            ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        constraints: const BoxConstraints(minHeight: AppSizes.actionHeight),
        border: _inputBorder(AppColors.outline),
        enabledBorder: _inputBorder(AppColors.outline),
        focusedBorder: _inputBorder(AppColors.primaryContainer, width: 2),
        disabledBorder: _inputBorder(AppColors.outlineVariant),
        errorBorder: _inputBorder(AppColors.error),
        focusedErrorBorder: _inputBorder(AppColors.error, width: 2),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
        helperStyle: textTheme.bodySmall?.copyWith(
          color: AppColors.onSurfaceVariant,
        ),
        errorStyle: textTheme.bodySmall?.copyWith(color: AppColors.error),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: const BorderSide(color: AppColors.outline),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.surfaceContainerHigh;
          }
          if (states.contains(WidgetState.selected)) {
            return AppColors.onPrimaryContainer;
          }
          return AppColors.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryContainer;
          }
          return AppColors.surfaceContainerLow;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.outlineVariant;
          }
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryContainer;
          }
          return AppColors.outline;
        }),
        trackOutlineWidth: WidgetStateProperty.resolveWith<double?>((states) {
          if (states.contains(WidgetState.focused)) return 2;
          return 1.5;
        }),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.surfaceContainerHigh;
          }
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryContainer;
          }
          return AppColors.surfaceContainerLowest;
        }),
        checkColor: WidgetStateProperty.all<Color>(AppColors.onPrimary),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.focused)) {
            return const BorderSide(color: AppColors.primary, width: 2);
          }
          return const BorderSide(color: AppColors.outline, width: 1.5);
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.primaryContainer,
        linearTrackColor: AppColors.surfaceContainerHigh,
        linearMinHeight: AppSizes.progressHeight,
        borderRadius: BorderRadius.circular(AppSizes.progressHeight / 2),
      ),
    );
  }

  static WidgetStateProperty<BorderSide?> _focusOutline({
    Color focusColor = AppColors.primary,
    BorderSide? baseSide,
  }) {
    return WidgetStateProperty.resolveWith<BorderSide?>((states) {
      if (states.contains(WidgetState.focused)) {
        return BorderSide(color: focusColor, width: 2);
      }
      return baseSide ?? BorderSide.none;
    });
  }

  static WidgetStateProperty<Color?> _buttonOverlay(
    Color color, {
    double focusAlpha = 0.12,
  }) {
    return WidgetStateProperty.resolveWith<Color?>((states) {
      if (states.contains(WidgetState.disabled)) return null;
      if (states.contains(WidgetState.pressed)) {
        return color.withValues(alpha: 0.24);
      }
      if (states.contains(WidgetState.focused)) {
        return color.withValues(alpha: focusAlpha);
      }
      if (states.contains(WidgetState.hovered)) {
        return color.withValues(alpha: 0.08);
      }
      return null;
    });
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1.5}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
