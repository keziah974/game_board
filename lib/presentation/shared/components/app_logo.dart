import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/theme/theme_model.dart';

/// Logo "Game Board" stylé selon le thème actuel :
/// - Cyber : effet glow cyan
/// - Ember : couleur or avec ombre
/// - Nova  : dégradé or vers orange
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.fontSize});

  final double? fontSize;

  static const String _title = 'Game Board';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final baseStyle = AppTypography.of(themeType).displayLarge.copyWith(
              fontSize: fontSize,
            );

        switch (themeType) {
          case AppThemeType.cyber:
            return Text(
              _title,
              textAlign: TextAlign.center,
              style: baseStyle.copyWith(
                color: colors.primary,
                shadows: [
                  Shadow(
                    color: colors.primary.withValues(alpha: 0.8),
                    blurRadius: 16,
                  ),
                  Shadow(
                    color: colors.primary.withValues(alpha: 0.4),
                    blurRadius: 32,
                  ),
                ],
              ),
            );
          case AppThemeType.ember:
            return Text(
              _title,
              textAlign: TextAlign.center,
              style: baseStyle.copyWith(
                color: colors.primary,
                shadows: const [
                  Shadow(
                    color: Colors.black54,
                    blurRadius: 6,
                    offset: Offset(2, 3),
                  ),
                ],
              ),
            );
          case AppThemeType.nova:
            return ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [colors.primary, colors.accent],
              ).createShader(bounds),
              child: Text(
                _title,
                textAlign: TextAlign.center,
                style: baseStyle.copyWith(color: Colors.white),
              ),
            );
        }
      },
    );
  }
}
