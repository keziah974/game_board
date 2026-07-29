import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/theme/theme_model.dart';

/// Carte stylée selon le thème actuel :
/// - Cyber : glassmorphism (blur + bordure cyan semi-transparente)
/// - Ember : dégradé brun, bordure dorée, ombre chaude
/// - Nova  : fond semi-transparent avec légère lueur
class ThemedCard extends StatelessWidget {
  const ThemedCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final radius = BorderRadius.circular(20);

        switch (themeType) {
          case AppThemeType.cyber:
            return ClipRRect(
              borderRadius: radius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: padding,
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    color: colors.surface.withValues(alpha: 0.35),
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.4),
                      width: 1.5,
                    ),
                  ),
                  child: child,
                ),
              ),
            );
          case AppThemeType.ember:
            return Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.surface,
                    colors.secondary.withValues(alpha: 0.55),
                  ],
                ),
                border: Border.all(color: colors.primary, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: child,
            );
          case AppThemeType.nova:
            return Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: radius,
                color: colors.surface.withValues(alpha: 0.55),
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.12),
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: child,
            );
        }
      },
    );
  }
}
