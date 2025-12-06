import 'package:flutter/material.dart';
import 'package:flutter_lena/shared/styles/app_radius.dart';
import 'package:flutter_lena/shared/styles/app_spacing.dart';
import 'package:flutter_lena/shared/styles/app_typography.dart';
import 'package:flutter_lena/config/theme/theme_extensions.dart';
import 'package:flutter_lena/config/theme/theme_provider.dart';

/// The centralized source of truth for the application's visual style.
///
/// This factory class generates [ThemeData] dynamically based on the
/// user's preferences ([AppThemeState]).
class AppTheme {
  // Private constructor to prevent instantiation
  AppTheme._();

  /// Creates a complete [ThemeData] object based on the provided configuration.
  static ThemeData create(AppThemeState state, Brightness brightness) {
    // 1. Generate the core ColorScheme from the user's seed color.
    //    We use the material 3 algorithm.
    ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: state.seedColor,
      brightness: brightness,
      dynamicSchemeVariant:
          DynamicSchemeVariant.fidelity, // More accurate branding
    );

    // 2. High Contrast Adjustments (WCAG AAA Compliance enforcement)
    //    If the user has enabled high contrast, we force specific strict colors.
    if (state.highContrast) {
      if (brightness == Brightness.light) {
        scheme = scheme.copyWith(
          surface: Colors.white,
          onSurface: Colors.black,
          primary: const Color(0xFF0000FF), // Pure Blue for max contrast
          onPrimary: Colors.white,
          error: const Color(0xFFB00020),
          outline: Colors.black,
        );
      } else {
        scheme = scheme.copyWith(
          surface: Colors.black,
          onSurface: Colors.white,
          primary: const Color(0xFFFFFF00), // Yellow on black is accessible
          onPrimary: Colors.black,
          error: const Color(0xFFFFB4AB),
          outline: Colors.white,
        );
      }
    }

    // 3. Define Semantic Extensions (Success, Warning, Info)
    //    These also adapt to brightness and contrast settings.
    final semanticColors = brightness == Brightness.light
        ? AppSemanticColors.light
        : AppSemanticColors.dark;

    // 4. Build the ThemeData
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,

      // Typography Scaling & System
      // We map our custom AppTypography into the standard TextTheme slots
      textTheme: TextTheme(
        displayLarge: AppTypography.h1.copyWith(color: scheme.onSurface),
        displayMedium: AppTypography.h2.copyWith(color: scheme.onSurface),
        displaySmall: AppTypography.h3.copyWith(color: scheme.onSurface),
        bodyLarge: AppTypography.bodyLg.copyWith(color: scheme.onSurface),
        bodyMedium: AppTypography.bodyMd.copyWith(color: scheme.onSurface),
        bodySmall: AppTypography.bodySm.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        labelLarge: AppTypography.label.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.bold,
        ),
      ).apply(fontSizeFactor: state.textScaleFactor),

      // Component Theme Overrides
      extensions: [semanticColors],

      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow, // M3 Card color
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: scheme.outlineVariant, width: 1),
          borderRadius: AppRadius.lgAll,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          elevation: 0,
          textStyle: AppTypography.label,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.outline),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          textStyle: AppTypography.label,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: AppTypography.label,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withOpacity(0.3),
        contentPadding: AppSpacing.mdAll,
        border: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: scheme.error),
        ),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant.withOpacity(0.7)),
      ),

      // Fix for "Theme verification" - ensure checkboxes/radios use primary
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return null;
        }),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return null;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onPrimary;
          }
          return scheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return scheme.surfaceContainerHighest;
        }),
      ),
    );
  }
}
