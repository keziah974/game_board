import 'dart:math';

import 'package:flutter/material.dart';

/// Logo du thème Ember : "Game Board" en serif doré, enlacé de lierre,
/// des herbes fines qui poussent en dessous et des feuilles d'or qui
/// tombent en arrière-plan.
///
/// [animation] pilote les boucles (période = 1.0) : pousse progressive du
/// lierre, oscillation des herbes, chute et balancement des feuilles.
class EmberLogoPainter extends CustomPainter {
  EmberLogoPainter({required this.animation}) : super(repaint: animation);

  final Animation<double> animation;

  static const Color _gold = Color(0xFFC8860A);
  static const Color _leafGold = Color(0xFFE8B84B);
  static const Color _ivy = Color(0xFF5A7A2A);
  static const Color _ivyLight = Color(0xFF6E9435);

  static TextPainter _buildText(String text, double fontSize) {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Georgia',
          fontFamilyFallback: const ['Times New Roman', 'serif'],
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          height: 1,
          color: _gold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  late final TextPainter _game = _buildText('Game ', 40);
  late final TextPainter _board = _buildText('Board', 26);

  /// Feuilles qui tombent : (x de départ, déphasage, rayon, dérive).
  static const List<List<double>> _fallingLeaves = [
    [40, 0.0, 4.5, 14],
    [130, 0.35, 3.5, -10],
    [215, 0.6, 5.0, 12],
    [285, 0.85, 4.0, -8],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final t = animation.value;

    _paintFallingLeaves(canvas, size, t);

    // Texte centré, "Board" plus petit et aligné sur la ligne de base.
    final totalWidth = _game.width + _board.width;
    final startX = (size.width - totalWidth) / 2;
    final baseY = (size.height - _game.height) / 2;

    _game.paint(canvas, Offset(startX, baseY));
    _board.paint(
      canvas,
      Offset(startX + _game.width, baseY + (_game.height - _board.height)),
    );

    final textRect = Rect.fromLTWH(
      startX,
      baseY,
      totalWidth,
      _game.height,
    );

    _paintIvy(canvas, t, textRect);
    _paintGrass(canvas, t, textRect, size);

    canvas.restore();
  }

  /// Lierre : deux tiges sinueuses qui s'enroulent autour du texte,
  /// tracées progressivement, avec des feuilles le long des tiges.
  void _paintIvy(Canvas canvas, double t, Rect textRect) {
    final stems = <Path>[
      _stemPath(textRect, top: true),
      _stemPath(textRect, top: false),
    ];

    // Pousse sur les deux premiers tiers de la boucle, puis reste en place.
    final progress = (t * 1.5).clamp(0.0, 1.0);

    final stemPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = _ivy;

    for (var s = 0; s < stems.length; s++) {
      for (final metric in stems[s].computeMetrics()) {
        final grown = metric.length * progress;
        canvas.drawPath(metric.extractPath(0, grown), stemPaint);

        // Feuilles réparties sur la portion déjà poussée.
        const leafCount = 7;
        for (var i = 1; i <= leafCount; i++) {
          final d = metric.length * i / (leafCount + 1);
          if (d > grown) break;
          final tangent = metric.getTangentForOffset(d);
          if (tangent == null) continue;
          _paintIvyLeaf(
            canvas,
            tangent.position,
            tangent.angle + (i.isEven ? 1.1 : -1.1),
            i.isEven ? _ivy : _ivyLight,
          );
        }
      }
    }
  }

  /// Tige sinueuse suivant le bord haut ou bas du texte.
  Path _stemPath(Rect r, {required bool top}) {
    final y = top ? r.top + 2 : r.bottom - 2;
    final amp = top ? -8.0 : 8.0;
    final path = Path()..moveTo(r.left - 14, y);
    const segments = 4;
    final dx = (r.width + 28) / segments;
    for (var i = 0; i < segments; i++) {
      final x0 = r.left - 14 + i * dx;
      path.quadraticBezierTo(
        x0 + dx / 2,
        y + (i.isEven ? amp : -amp),
        x0 + dx,
        y,
      );
    }
    return path;
  }

  /// Feuille de lierre : ellipse verte orientée le long de la tige.
  void _paintIvyLeaf(Canvas canvas, Offset at, double angle, Color color) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -3), width: 5, height: 8),
      Paint()..color = color,
    );
    canvas.restore();
  }

  /// Herbes fines qui poussent sous le texte et oscillent doucement.
  void _paintGrass(Canvas canvas, double t, Rect textRect, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..color = _ivy.withValues(alpha: 0.8);

    final baseY = size.height;
    const bladeCount = 18;
    for (var i = 0; i < bladeCount; i++) {
      final x = textRect.left + textRect.width * i / (bladeCount - 1);
      // Hauteur pseudo-aléatoire mais stable, dérivée de l'index.
      final height = 10 + 8 * ((i * 37) % 11) / 11;
      // Oscillation propre à chaque brin (déphasage par index).
      final sway = 4 * sin(2 * pi * t + i * 0.7);
      canvas.drawPath(
        Path()
          ..moveTo(x, baseY)
          ..quadraticBezierTo(
            x + sway / 2,
            baseY - height / 2,
            x + sway,
            baseY - height,
          ),
        paint,
      );
    }
  }

  /// Feuilles d'or qui tombent en fond, en se balançant latéralement.
  void _paintFallingLeaves(Canvas canvas, Size size, double t) {
    final paint = Paint();
    for (final leaf in _fallingLeaves) {
      final phase = (t + leaf[1]) % 1.0;
      final y = phase * (size.height + 16) - 8;
      final drift = leaf[3] * sin(2 * pi * phase * 2);
      final x = leaf[0] + drift;
      // Fondu aux extrémités de la chute.
      final fade = sin(pi * phase).clamp(0.0, 1.0);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(2 * pi * phase);
      paint.color = _leafGold.withValues(alpha: 0.45 * fade);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: leaf[2],
          height: leaf[2] * 1.8,
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(EmberLogoPainter oldDelegate) => false;
}
