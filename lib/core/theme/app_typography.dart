import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'theme_model.dart';

/// Jeu de styles de texte propre à chaque thème.
///
/// - Cyber : Orbitron (titres) + Exo 2 (texte)
/// - Ember : Cinzel (titres) + Lora (texte)
/// - Nova  : Space Grotesk (tout)
class AppTypography {
  const AppTypography._({
    required this.displayLarge,
    required this.displayMedium,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.labelLarge,
  });

  final TextStyle displayLarge;
  final TextStyle displayMedium;
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle labelLarge;

  factory AppTypography.of(AppThemeType type) {
    final colors = AppColors.of(type);
    switch (type) {
      case AppThemeType.cyber:
        return AppTypography._(
          displayLarge: GoogleFonts.orbitron(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            color: colors.textPrimary,
          ),
          displayMedium: GoogleFonts.orbitron(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: colors.textPrimary,
          ),
          bodyLarge: GoogleFonts.exo2(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: colors.textPrimary,
          ),
          bodyMedium: GoogleFonts.exo2(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: colors.textSecondary,
          ),
          labelLarge: GoogleFonts.exo2(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
            color: colors.textPrimary,
          ),
        );
      case AppThemeType.ember:
        return AppTypography._(
          displayLarge: GoogleFonts.cinzel(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: colors.textPrimary,
          ),
          displayMedium: GoogleFonts.cinzel(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
            color: colors.textPrimary,
          ),
          bodyLarge: GoogleFonts.lora(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: colors.textPrimary,
          ),
          bodyMedium: GoogleFonts.lora(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: colors.textSecondary,
          ),
          labelLarge: GoogleFonts.lora(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: colors.textPrimary,
          ),
        );
      case AppThemeType.nova:
        return AppTypography._(
          displayLarge: GoogleFonts.spaceGrotesk(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: colors.textPrimary,
          ),
          displayMedium: GoogleFonts.spaceGrotesk(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
            color: colors.textPrimary,
          ),
          bodyLarge: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: colors.textPrimary,
          ),
          bodyMedium: GoogleFonts.spaceGrotesk(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: colors.textSecondary,
          ),
          labelLarge: GoogleFonts.spaceGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: colors.textPrimary,
          ),
        );
    }
  }
}
