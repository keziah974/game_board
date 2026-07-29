import 'package:flutter/material.dart';

import 'theme_model.dart';

/// Palette de couleurs commune à tous les thèmes de l'application.
abstract class AppColors {
  const AppColors();

  Color get background;
  Color get surface;
  Color get primary;
  Color get secondary;
  Color get accent;
  Color get textPrimary;
  Color get textSecondary;
  Color get boardLight;
  Color get boardDark;
  Color get piece1;
  Color get piece2;
  Color get boardBorder;
  Color get winHighlight;

  static AppColors of(AppThemeType type) {
    switch (type) {
      case AppThemeType.cyber:
        return const CyberColors();
      case AppThemeType.ember:
        return const EmberColors();
      case AppThemeType.nova:
        return const NovaColors();
    }
  }
}

class CyberColors extends AppColors {
  const CyberColors();

  @override
  Color get background => const Color(0xFF0A0E1A);
  @override
  Color get surface => const Color(0xFF131A2E);
  @override
  Color get primary => const Color(0xFF00F5FF);
  @override
  Color get secondary => const Color(0xFF7B2FFF);
  @override
  Color get accent => const Color(0xFFFF2D78);
  @override
  Color get textPrimary => const Color(0xFFEAF6FF);
  @override
  Color get textSecondary => const Color(0xFF8A9BB8);
  @override
  Color get boardLight => const Color(0xFF1C2A4A);
  @override
  Color get boardDark => const Color(0xFF101830);
  @override
  Color get piece1 => const Color(0xFF00F5FF);
  @override
  Color get piece2 => const Color(0xFFFF2D78);
  @override
  Color get boardBorder => const Color(0xFF00F5FF);
  @override
  Color get winHighlight => const Color(0xFF00FF9C);
}

class EmberColors extends AppColors {
  const EmberColors();

  @override
  Color get background => const Color(0xFF2C1810);
  @override
  Color get surface => const Color(0xFF3E2418);
  @override
  Color get primary => const Color(0xFFC8860A);
  @override
  Color get secondary => const Color(0xFF8B4513);
  @override
  Color get accent => const Color(0xFFF5DEB3);
  @override
  Color get textPrimary => const Color(0xFFF5DEB3);
  @override
  Color get textSecondary => const Color(0xFFC4A484);
  @override
  Color get boardLight => const Color(0xFF5C3A24);
  @override
  Color get boardDark => const Color(0xFF3B2114);
  @override
  Color get piece1 => const Color(0xFFC8860A);
  @override
  Color get piece2 => const Color(0xFF6B2E12);
  @override
  Color get boardBorder => const Color(0xFFC8860A);
  @override
  Color get winHighlight => const Color(0xFFFFD24D);
}

class NovaColors extends AppColors {
  const NovaColors();

  @override
  Color get background => const Color(0xFF05010F);
  @override
  Color get surface => const Color(0xFF120B26);
  @override
  Color get primary => const Color(0xFFFFD700);
  @override
  Color get secondary => const Color(0xFF4169E1);
  @override
  Color get accent => const Color(0xFFFF6B35);
  @override
  Color get textPrimary => const Color(0xFFF8F4FF);
  @override
  Color get textSecondary => const Color(0xFF9C93B8);
  @override
  Color get boardLight => const Color(0xFF241A45);
  @override
  Color get boardDark => const Color(0xFF140D2E);
  @override
  Color get piece1 => const Color(0xFFFFD700);
  @override
  Color get piece2 => const Color(0xFF4169E1);
  @override
  Color get boardBorder => const Color(0xFFFFD700);
  @override
  Color get winHighlight => const Color(0xFFFF6B35);
}
