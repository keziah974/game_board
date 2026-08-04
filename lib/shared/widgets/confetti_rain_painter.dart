import 'dart:math';

import 'package:flutter/material.dart';

/// Pluie de confettis discrète : 15 petits rectangles colorés qui tombent
/// depuis le haut de la zone peinte (le plateau de jeu), sans explosion.
///
/// [progress] va de 0 (départ) à 1 (fin de la chute).
class ConfettiRainPainter extends CustomPainter {
  const ConfettiRainPainter({
    required this.progress,
    required this.colors,
  });

  final double progress;

  /// Palette du thème, piochée cycliquement par confetti.
  final List<Color> colors;

  static const int _count = 15;
  static const double _maxWidth = 6;
  static const double _maxHeight = 10;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || size.isEmpty) return;

    // Graine fixe : la disposition reste stable d'une frame à l'autre.
    final random = Random(7);
    final paint = Paint();

    for (var i = 0; i < _count; i++) {
      final startX = random.nextDouble() * size.width;
      // Départs échelonnés : la pluie s'étale au lieu de tomber d'un bloc.
      final delay = random.nextDouble() * 0.4;
      final speed = 0.7 + random.nextDouble() * 0.4;
      final drift = (random.nextDouble() - 0.5) * 40;
      final spin = (random.nextDouble() - 0.5) * 5;
      final w = _maxWidth * (0.6 + random.nextDouble() * 0.4);
      final h = _maxHeight * (0.6 + random.nextDouble() * 0.4);

      if (progress <= delay) continue;
      final t = ((progress - delay) / (1 - delay) * speed).clamp(0.0, 1.0);

      final x = startX + drift * t;
      final y = t * (size.height + h) - h;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(spin * t);
      // Fondu sur le dernier tiers de la chute.
      final fade = t < 0.7 ? 1.0 : (1 - (t - 0.7) / 0.3);
      paint.color = colors[i % colors.length]
          .withValues(alpha: 0.85 * fade.clamp(0.0, 1.0));
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiRainPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.colors != colors;
}
