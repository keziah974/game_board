import 'dart:math';

import 'package:flutter/material.dart';

/// Pluie de confettis : 20 petits rectangles colorés qui tombent en
/// tournoyant et s'estompent, sur une passe unique de ~1 s.
///
/// [progress] va de 0 (départ) à 1 (fin de la chute).
class ConfettiPainter extends CustomPainter {
  const ConfettiPainter({
    required this.progress,
    required this.colors,
  });

  final double progress;

  /// Palette utilisée, piochée cycliquement par confetti.
  final List<Color> colors;

  static const int _count = 20;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    // Graine fixe : la disposition est stable d'une frame à l'autre.
    final random = Random(42);
    final paint = Paint();

    for (var i = 0; i < _count; i++) {
      final startX = random.nextDouble() * size.width;
      final delay = random.nextDouble() * 0.3;
      final speed = 0.8 + random.nextDouble() * 0.5;
      final drift = (random.nextDouble() - 0.5) * 60;
      final spin = (random.nextDouble() - 0.5) * 8;
      final w = 5 + random.nextDouble() * 4;
      final h = 8 + random.nextDouble() * 5;

      final t = ((progress - delay) / (1 - delay) * speed).clamp(0.0, 1.0);
      if (t <= 0) continue;

      final x = startX + drift * t;
      final y = t * (size.height + 40) - 20;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(spin * t);
      paint.color =
          colors[i % colors.length].withValues(alpha: (1 - t).clamp(0.0, 1.0));
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.colors != colors;
}
