import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';
import 'theme_model.dart';

/// Construit le [ThemeData] complet correspondant à chaque [AppThemeType].
class AppTheme {
  const AppTheme._();

  static ThemeData of(AppThemeType type) {
    final colors = AppColors.of(type);
    final typography = AppTypography.of(type);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: colors.background,
      colorScheme: ColorScheme.dark(
        surface: colors.surface,
        primary: colors.primary,
        secondary: colors.secondary,
        tertiary: colors.accent,
        onSurface: colors.textPrimary,
        onPrimary: colors.background,
        onSecondary: colors.textPrimary,
      ),
      textTheme: TextTheme(
        displayLarge: typography.displayLarge,
        displayMedium: typography.displayMedium,
        bodyLarge: typography.bodyLarge,
        bodyMedium: typography.bodyMedium,
        labelLarge: typography.labelLarge,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: typography.displayMedium,
        iconTheme: IconThemeData(color: colors.primary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface.withValues(alpha: 0.6),
        hintStyle: typography.bodyMedium,
        labelStyle: typography.bodyMedium,
        prefixIconColor: colors.textSecondary,
        suffixIconColor: colors.textSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.textSecondary.withValues(alpha: 0.4)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.textSecondary.withValues(alpha: 0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
      dividerColor: colors.textSecondary.withValues(alpha: 0.2),
      iconTheme: IconThemeData(color: colors.primary),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.surface,
        contentTextStyle: typography.bodyLarge,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
