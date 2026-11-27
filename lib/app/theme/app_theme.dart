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
      navigationBarTheme: _navigationBarTheme(colorScheme, textTheme),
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
      dialogTheme: _dialogTheme(colorScheme, textTheme),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.primaryContainer,
        linearTrackColor: AppColors.surfaceContainerHigh,
        linearMinHeight: AppSizes.progressHeight,
        borderRadius: BorderRadius.circular(AppSizes.progressHeight / 2),
      ),
    );
  }

  static ThemeData forContrast({required bool enabled}) {
    return enabled ? highContrast() : light();
  }

  static ThemeData highContrast() {
    final base = light();
    final colorScheme = const ColorScheme.light(
      primary: Color(0xFF003B37),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFF004F49),
      onPrimaryContainer: Colors.white,
      secondary: Color(0xFF003E2A),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFF00472F),
      onSecondaryContainer: Colors.white,
      tertiary: Color(0xFF4A3500),
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFF5C4300),
      onTertiaryContainer: Colors.white,
      error: Color(0xFF8E0000),
      onError: Colors.white,
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF410002),
      surface: Colors.white,
      onSurface: Colors.black,
      onSurfaceVariant: Color(0xFF111111),
      outline: Colors.black,
      outlineVariant: Color(0xFF4A4A4A),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Color(0xFFF2F2F2),
      surfaceContainer: Color(0xFFE8E8E8),
      surfaceContainerHigh: Color(0xFFDDDDDD),
      surfaceContainerHighest: Color(0xFFD2D2D2),
      inverseSurface: Color(0xFF111111),
      onInverseSurface: Colors.white,
      inversePrimary: Color(0xFF80D5CB),
      surfaceTint: Colors.transparent,
    );

    final textTheme = base.textTheme.apply(
      bodyColor: Colors.black,
      displayColor: Colors.black,
    );

    return base.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: Colors.white,
      canvasColor: Colors.white,
      textTheme: textTheme,
      navigationBarTheme: _navigationBarTheme(colorScheme, textTheme),
      iconTheme: const IconThemeData(color: Colors.black),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              backgroundColor: colorScheme.primaryContainer,
              foregroundColor: colorScheme.onPrimaryContainer,
              disabledBackgroundColor: colorScheme.surfaceContainerHigh,
              disabledForegroundColor: colorScheme.onSurfaceVariant,
              minimumSize: const Size.fromHeight(AppSizes.actionHeight),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
              ),
              textStyle: textTheme.labelLarge,
              tapTargetSize: MaterialTapTargetSize.padded,
            ).copyWith(
              side: _focusOutline(focusColor: colorScheme.onPrimaryContainer),
              overlayColor: _buttonOverlay(
                colorScheme.onPrimaryContainer,
              ),
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              backgroundColor: colorScheme.secondaryContainer,
              foregroundColor: colorScheme.onSecondaryContainer,
              disabledBackgroundColor: colorScheme.surfaceContainerHigh,
              disabledForegroundColor: colorScheme.onSurfaceVariant,
              minimumSize: const Size.fromHeight(AppSizes.actionHeight),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
              ),
              textStyle: textTheme.labelLarge,
              tapTargetSize: MaterialTapTargetSize.padded,
            ).copyWith(
              side: _focusOutline(
                baseSide: BorderSide(
                  color: colorScheme.onSecondaryContainer,
                  width: 1.5,
                ),
              ),
              overlayColor: _buttonOverlay(colorScheme.onSecondaryContainer),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style:
            TextButton.styleFrom(
              foregroundColor: colorScheme.primary,
              disabledForegroundColor: colorScheme.onSurfaceVariant,
              minimumSize: const Size.fromHeight(AppSizes.actionHeight),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
              ),
              textStyle: textTheme.labelLarge,
              tapTargetSize: MaterialTapTargetSize.padded,
            ).copyWith(
              side: _focusOutline(focusColor: colorScheme.primary),
              overlayColor: _buttonOverlay(colorScheme.primary),
            ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: const BorderSide(color: Colors.black, width: 2),
        ),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: Colors.white,
        border: _inputBorder(Colors.black, width: 2),
        enabledBorder: _inputBorder(Colors.black, width: 2),
        focusedBorder: _inputBorder(colorScheme.primary, width: 2.5),
        errorBorder: _inputBorder(colorScheme.error, width: 2),
        focusedErrorBorder: _inputBorder(colorScheme.error, width: 2.5),
        labelStyle: textTheme.bodyMedium?.copyWith(color: Colors.black),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: const Color(0xFF333333),
        ),
        helperStyle: textTheme.bodySmall?.copyWith(
          color: const Color(0xFF222222),
        ),
        errorStyle: textTheme.bodySmall?.copyWith(color: colorScheme.error),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.surfaceContainerHigh;
          }
          if (states.contains(WidgetState.selected)) {
            return colorScheme.onPrimaryContainer;
          }
          return colorScheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primaryContainer;
          }
          return colorScheme.surfaceContainerLow;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.outlineVariant;
          }
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primaryContainer;
          }
          return colorScheme.outline;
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
            return colorScheme.surfaceContainerHigh;
          }
          if (states.contains(WidgetState.selected)) {
            return colorScheme.primaryContainer;
          }
          return colorScheme.surfaceContainerLowest;
        }),
        checkColor: WidgetStateProperty.all<Color>(colorScheme.onPrimary),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.focused)) {
            return BorderSide(color: colorScheme.primary, width: 2);
          }
          return BorderSide(color: colorScheme.outline, width: 1.5);
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      dialogTheme: _dialogTheme(colorScheme, textTheme),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primaryContainer,
        linearTrackColor: colorScheme.surfaceContainerHigh,
        linearMinHeight: AppSizes.progressHeight,
        borderRadius: BorderRadius.circular(AppSizes.progressHeight / 2),
      ),
      dividerTheme: const DividerThemeData(color: Colors.black, thickness: 1),
    );
  }

  static DialogThemeData _dialogTheme(
    ColorScheme colors,
    TextTheme textTheme,
  ) {
    return DialogThemeData(
      backgroundColor: colors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.outlineVariant),
      ),
      titleTextStyle: textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: colors.onSurfaceVariant,
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
    );
  }

  static NavigationBarThemeData _navigationBarTheme(
    ColorScheme colors,
    TextTheme textTheme,
  ) {
    final labelStyle = textTheme.labelSmall ?? const TextStyle(fontSize: 12);

    return NavigationBarThemeData(
      backgroundColor: colors.surfaceContainer,
      indicatorColor: colors.secondaryContainer,
      indicatorShape: const StadiumBorder(),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelPadding: const EdgeInsets.symmetric(horizontal: 2),
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
        final selected = states.contains(WidgetState.selected);
        return labelStyle.copyWith(
          color: selected
              ? colors.onSecondaryContainer
              : colors.onSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected
              ? colors.onSecondaryContainer
              : colors.onSurfaceVariant,
        );
      }),
      overlayColor: _buttonOverlay(colors.onSurfaceVariant),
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
