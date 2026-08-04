import 'package:flutter/material.dart';

/// Tête de robot dessinée intégralement au Canvas (aucun emoji) :
/// tête arrondie grise, deux yeux à la couleur primary du thème, antenne
/// et bouche à trois tirets.
///
/// [blink] vaut 1.0 yeux ouverts et 0.0 yeux fermés ; les valeurs
/// intermédiaires écrasent les yeux verticalement.
class RobotHeadPainter extends CustomPainter {
  const RobotHeadPainter({
    required this.eyeColor,
    required this.blink,
  });

  final Color eyeColor;
  final double blink;

  static const Color _headColor = Color(0xFFC9D0DC);
  static const Color _headShade = Color(0xFF98A2B3);

  @override
  void paint(Canvas canvas, Size size) {
    // Tout est exprimé dans un repère 40x40 puis mis à l'échelle.
    canvas.save();
    canvas.scale(size.width / 40, size.height / 40);

    final paint = Paint();

    // Antenne : tige fine + petite boule.
    paint
      ..color = _headShade
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(20, 9), const Offset(20, 4), paint);

    paint.style = PaintingStyle.fill;
    paint.color = eyeColor;
    canvas.drawCircle(const Offset(20, 3), 2.2, paint);

    // Tête : rectangle arrondi gris clair.
    paint.color = _headColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(7, 9, 26, 24),
        const Radius.circular(7),
      ),
      paint,
    );

    // Yeux : rectangles arrondis qui se ferment via [blink].
    final eyeHeight = 6.0 * blink.clamp(0.0, 1.0);
    paint.color = eyeColor;
    for (final cx in [15.0, 25.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, 18),
            width: 6,
            // Une paupière fermée reste un trait fin plutôt qu'un vide.
            height: eyeHeight.clamp(1.2, 6.0),
          ),
          const Radius.circular(2),
        ),
        paint,
      );
    }

    // Bouche : ligne horizontale surmontée de 3 petits tirets.
    paint
      ..color = _headShade
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawLine(const Offset(13, 27), const Offset(27, 27), paint);

    paint.strokeWidth = 1.6;
    for (final cx in [16.0, 20.0, 24.0]) {
      canvas.drawLine(Offset(cx, 25), Offset(cx, 27), paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(RobotHeadPainter oldDelegate) =>
      oldDelegate.blink != blink || oldDelegate.eyeColor != eyeColor;
}
