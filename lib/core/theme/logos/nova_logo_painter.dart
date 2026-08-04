import 'dart:math';

import 'package:flutter/material.dart';

/// Logo du thème Nova : "Game" en or stellaire, "Board" en bleu royal,
/// une fusée pixel art qui rentre dans le "B" depuis le bas-gauche,
/// sur un champ d'étoiles scintillantes.
///
/// [animation] pilote les boucles (période = 1.0) : scintillement des
/// étoiles, pulsation de la flamme, défilement de la traînée et rotation
/// des étoiles à 4 branches. Toutes les fréquences sont des multiples
/// entiers pour une boucle parfaitement continue.
class NovaLogoPainter extends CustomPainter {
  NovaLogoPainter({required this.animation}) : super(repaint: animation);

  final Animation<double> animation;

  static const Color _gold = Color(0xFFFFD700);
  static const Color _blue = Color(0xFF4169E1);
  static const Color _orange = Color(0xFFFF6B35);
  static const Color _flameYellow = Color(0xFFFFE066);
  static const Color _rocketBody = Color(0xFFE8E8F0);
  static const Color _porthole = Color(0xFF87CEFA);

  /// Étoiles du fond : (x, y, rayon, déphasage du scintillement).
  static const List<List<double>> _stars = [
    [18, 12, 1.6, 0.0],
    [46, 64, 1.0, 1.3],
    [72, 18, 2.0, 2.1],
    [112, 68, 1.2, 0.7],
    [150, 8, 1.5, 3.2],
    [196, 58, 1.0, 4.0],
    [238, 12, 1.9, 2.6],
    [268, 66, 1.2, 5.1],
    [304, 30, 1.6, 1.8],
    [90, 42, 0.9, 4.7],
    [170, 30, 0.8, 3.8],
  ];

  /// Étoiles à 4 branches en or : (x, y, rayon).
  static const List<List<double>> _sparkles = [
    [296, 14, 7],
    [26, 62, 5],
  ];

  static TextPainter _buildText(String text, Color color) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'monospace',
          fontFamilyFallback: const ['Courier New', 'Courier'],
          fontSize: 40,
          fontWeight: FontWeight.w700,
          height: 1,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  late final TextPainter _game = _buildText('Game ', _gold);
  late final TextPainter _b = _buildText('B', _blue);
  late final TextPainter _oard = _buildText('oard', _blue);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final t = animation.value;

    _paintStars(canvas, t);
    _paintSparkles(canvas, t);

    // Texte centré : "Game " or, puis "B" + "oard" bleu.
    final totalWidth = _game.width + _b.width + _oard.width;
    final startX = (size.width - totalWidth) / 2;
    final textY = (size.height - _game.height) / 2;

    _game.paint(canvas, Offset(startX, textY));
    final bX = startX + _game.width;
    _b.paint(canvas, Offset(bX, textY));
    _oard.paint(canvas, Offset(bX + _b.width, textY));

    // La fusée rentre dans le B depuis le bas-gauche, en diagonale.
    _paintRocket(
      canvas,
      t,
      center: Offset(bX + _b.width * 0.15, textY + _b.height * 0.80),
    );

    canvas.restore();
  }

  void _paintStars(Canvas canvas, double t) {
    final paint = Paint();
    for (final star in _stars) {
      final twinkle = 0.5 + 0.5 * sin(2 * pi * (2 * t) + star[3]);
      paint.color = Colors.white.withValues(alpha: 0.25 + 0.55 * twinkle);
      canvas.drawCircle(Offset(star[0], star[1]), star[2], paint);
    }
  }

  void _paintSparkles(Canvas canvas, double t) {
    final paint = Paint()..color = _gold;
    for (final sparkle in _sparkles) {
      canvas.save();
      canvas.translate(sparkle[0], sparkle[1]);
      // Rotation lente : un quart de tour par boucle (symétrie 90° du
      // motif → boucle continue).
      canvas.rotate(t * pi / 2);
      canvas.drawPath(_sparklePath(sparkle[2]), paint);
      canvas.restore();
    }
  }

  /// Étoile à 4 branches (style scintillement).
  Path _sparklePath(double radius) {
    final inner = radius * 0.3;
    final path = Path();
    for (var i = 0; i < 4; i++) {
      final outerAngle = i * pi / 2 - pi / 2;
      final innerAngle = outerAngle + pi / 4;
      final outer = Offset(cos(outerAngle), sin(outerAngle)) * radius;
      final innerPt = Offset(cos(innerAngle), sin(innerAngle)) * inner;
      if (i == 0) {
        path.moveTo(outer.dx, outer.dy);
      } else {
        path.lineTo(outer.dx, outer.dy);
      }
      path.lineTo(innerPt.dx, innerPt.dy);
    }
    path.close();
    return path;
  }

  /// Fusée pixel art rétro, dessinée nez vers le haut dans son repère
  /// local puis inclinée à 45° (elle monte vers la droite, dans le B).
  void _paintRocket(Canvas canvas, double t, {required Offset center}) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(pi / 4);

    final paint = Paint();

    // Traînée : pointillés orange qui défilent et s'estompent.
    // 3 périodes de défilement par boucle → continu.
    const dashPeriod = 8.0;
    const trailStart = 16.0;
    const trailLength = 32.0;
    for (var i = 0; i < 4; i++) {
      final y = trailStart + (i * dashPeriod + t * 3 * dashPeriod) %
          (4 * dashPeriod);
      final fade = (1 - (y - trailStart) / trailLength).clamp(0.0, 1.0);
      paint.color = _orange.withValues(alpha: 0.7 * fade);
      canvas.drawRect(Rect.fromLTWH(-1.5, y, 3, 4), paint);
    }

    // Flamme : ovale orange/jaune qui pulse (0.8 → 1.2).
    final flameScale = 1.0 + 0.2 * sin(2 * pi * (3 * t));
    canvas.save();
    canvas.translate(0, 8);
    canvas.scale(flameScale);
    paint.color = _orange;
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, 3), width: 7, height: 10), paint);
    paint.color = _flameYellow;
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, 2), width: 4, height: 6), paint);
    canvas.restore();

    // Ailerons : 2 triangles orange en bas du corps.
    paint.color = _orange;
    canvas.drawPath(
      Path()
        ..moveTo(-4.5, 2)
        ..lineTo(-8, 8)
        ..lineTo(-4.5, 8)
        ..close(),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(4.5, 2)
        ..lineTo(8, 8)
        ..lineTo(4.5, 8)
        ..close(),
      paint,
    );

    // Corps : rectangle arrondi blanc/gris clair.
    paint.color = _rocketBody;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-4.5, -6, 9, 14),
        const Radius.circular(2),
      ),
      paint,
    );

    // Nez : triangle pointu blanc.
    canvas.drawPath(
      Path()
        ..moveTo(0, -13)
        ..lineTo(-4.5, -6)
        ..lineTo(4.5, -6)
        ..close(),
      paint,
    );

    // Hublot : petit cercle bleu clair.
    paint.color = _porthole;
    canvas.drawCircle(const Offset(0, -2), 2.4, paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(NovaLogoPainter oldDelegate) => false;
}
