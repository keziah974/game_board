import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_cubit.dart';
import '../../core/theme/theme_model.dart';

/// Overlay semi-transparent affiché pendant que l'IA calcule son coup :
/// "L'IA réfléchit" suivi de 3 points qui clignotent en décalé.
class BotThinkingOverlay extends StatefulWidget {
  const BotThinkingOverlay({super.key});

  @override
  State<BotThinkingOverlay> createState() => _BotThinkingOverlayState();
}

class _BotThinkingOverlayState extends State<BotThinkingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Opacité du point [index] : chaque point clignote avec un décalage
  /// d'un tiers de cycle.
  double _dotOpacity(int index) {
    final phase = (_controller.value - index / 3) % 1.0;
    return phase < 0.5 ? 1.0 : 0.25;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final typography = AppTypography.of(themeType);

        return Positioned.fill(
          child: ColoredBox(
            color: colors.background.withValues(alpha: 0.65),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: colors.surface,
                  border: Border.all(
                    color: colors.primary.withValues(alpha: 0.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: 0.2),
                      blurRadius: 18,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('L\'IA réfléchit', style: typography.bodyLarge),
                    const SizedBox(width: 6),
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < 3; i++)
                              Opacity(
                                opacity: _dotOpacity(i),
                                child: Text(
                                  '.',
                                  style: typography.displayMedium.copyWith(
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
