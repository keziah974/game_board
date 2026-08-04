import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_cubit.dart';
import '../../core/theme/theme_model.dart';

/// Bulle de chat style iMessage affichée à côté de l'avatar du bot pendant
/// qu'il calcule son coup : trois points qui clignotent en séquence, avec
/// une petite queue triangulaire pointant vers l'avatar.
class BotThinkingBubble extends StatefulWidget {
  const BotThinkingBubble({super.key});

  @override
  State<BotThinkingBubble> createState() => _BotThinkingBubbleState();
}

class _BotThinkingBubbleState extends State<BotThinkingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Opacité du point [index] : décalage de 200 ms sur un cycle de 600 ms,
  /// soit un tiers de cycle par point.
  double _dotOpacity(int index) {
    final phase = (_controller.value - index / 3) % 1.0;
    return phase < 0.5 ? 1.0 : 0.3;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Queue de la bulle, pointant vers le RobotHead à sa gauche.
            CustomPaint(
              size: const Size(6, 10),
              painter: _BubbleTailPainter(color: colors.surface),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: colors.surface,
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.4),
                ),
              ),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Padding(
                          padding: EdgeInsets.only(left: i == 0 ? 0 : 4),
                          child: Opacity(
                            opacity: _dotOpacity(i),
                            child: Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colors.primary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Petit triangle formant la pointe de la bulle.
class _BubbleTailPainter extends CustomPainter {
  const _BubbleTailPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height / 2)
        ..lineTo(size.width, size.height * 0.15)
        ..lineTo(size.width, size.height * 0.85)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BubbleTailPainter oldDelegate) =>
      oldDelegate.color != color;
}
