import 'dart:math';

import 'package:flutter/material.dart';

/// Logo du thème Cyber : "Game Board" en cyan néon, un circuit imprimé
/// qui se dessine à l'intérieur du "G", sur une grille de points, balayé
/// par une ligne de scan rose.
///
/// [animation] pilote les boucles (période = 1.0) : tracé progressif du
/// circuit, descente de la ligne de scan, clignotement des nœuds et
/// glitch périodique du texte.
class CyberLogoPainter extends CustomPainter {
  CyberLogoPainter({required this.animation}) : super(repaint: animation);

  final Animation<double> animation;

  static const Color _cyan = Color(0xFF00F5FF);
  static const Color _violet = Color(0xFF7B2FFF);
  static const Color _pink = Color(0xFFFF2D78);

  /// Durée du glitch rapporté à la boucle : sur un contrôleur de 4 s,
  /// 50 ms ≈ 0.0125 de la période. Le glitch se déclenche 4 fois par
  /// boucle, soit toutes les secondes environ.
  static const double _glitchDuration = 0.0125;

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

  late final TextPainter _g = _buildText('G', _cyan);
  late final TextPainter _ame = _buildText('ame ', _cyan);
  late final TextPainter _board = _buildText('Board', _violet);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final t = animation.value;

    _paintDotGrid(canvas, size);

    // Glitch : léger décalage horizontal du texte, 4 fois par boucle.
    final glitchPhase = (t * 4) % 1.0;
    final glitching = glitchPhase < _glitchDuration * 4;
    final glitchOffset = glitching ? (glitchPhase < _glitchDuration * 2 ? 3.0 : -2.0) : 0.0;

    final totalWidth = _g.width + _ame.width + _board.width;
    final startX = (size.width - totalWidth) / 2 + glitchOffset;
    final textY = (size.height - _g.height) / 2;

    _g.paint(canvas, Offset(startX, textY));
    _ame.paint(canvas, Offset(startX + _g.width, textY));
    _board.paint(canvas, Offset(startX + _g.width + _ame.width, textY));

    // Circuit imprimé tracé à l'intérieur du G, plus quelques branches
    // qui s'en échappent.
    _paintCircuit(
      canvas,
      t,
      origin: Offset(startX, textY),
      box: Size(_g.width, _g.height),
    );

    _paintScanLine(canvas, size, t);

    canvas.restore();
  }

  /// Grille de points de fond, discrète (opacité 0.2).
  void _paintDotGrid(Canvas canvas, Size size) {
    final paint = Paint()..color = _cyan.withValues(alpha: 0.2);
    const step = 12.0;
    for (var x = step / 2; x < size.width; x += step) {
      for (var y = step / 2; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 0.8, paint);
      }
    }
  }

  /// Segments du circuit, en coordonnées normalisées (0..1) dans la boîte
  /// du "G" : les 4 premiers restent à l'intérieur, les suivants sont les
  /// branches qui partent vers l'extérieur.
  static const List<List<double>> _circuitSegments = [
    // Intérieur du G.
    [0.25, 0.30, 0.75, 0.30],
    [0.75, 0.30, 0.75, 0.55],
    [0.30, 0.55, 0.75, 0.55],
    [0.30, 0.55, 0.30, 0.78],
    [0.30, 0.78, 0.70, 0.78],
    // Branches vers l'extérieur.
    [0.75, 0.30, 1.25, 0.14],
    [0.70, 0.78, 1.20, 0.92],
    [0.25, 0.30, -0.25, 0.16],
    [0.30, 0.78, -0.20, 0.90],
  ];

  void _paintCircuit(
    Canvas canvas,
    double t, {
    required Offset origin,
    required Size box,
  }) {
    Offset toLocal(double nx, double ny) =>
        origin + Offset(nx * box.width, ny * box.height);

    final path = Path();
    for (final s in _circuitSegments) {
      path.moveTo(toLocal(s[0], s[1]).dx, toLocal(s[0], s[1]).dy);
      path.lineTo(toLocal(s[2], s[3]).dx, toLocal(s[2], s[3]).dy);
    }

    // Tracé progressif : le circuit se dessine sur la première moitié de
    // la boucle, reste complet ensuite.
    final progress = (t * 2).clamp(0.0, 1.0);
    final drawn = Path();
    for (final metric in path.computeMetrics()) {
      drawn.addPath(
        metric.extractPath(0, metric.length * progress),
        Offset.zero,
      );
    }

    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = _cyan.withValues(alpha: 0.85),
    );

    // Nœuds : petits cercles aux extrémités des segments, qui clignotent
    // une fois le tracé passé sur eux.
    final nodePaint = Paint();
    var i = 0;
    for (final s in _circuitSegments) {
      for (final pt in [toLocal(s[0], s[1]), toLocal(s[2], s[3])]) {
        final blink = 0.5 + 0.5 * sin(2 * pi * (3 * t) + i * 0.9);
        nodePaint.color = _cyan.withValues(alpha: progress * (0.3 + 0.7 * blink));
        canvas.drawCircle(pt, 1.8, nodePaint);
        i++;
      }
    }
  }

  /// Ligne de scan horizontale rose, en tirets, qui descend en boucle.
  void _paintScanLine(Canvas canvas, Size size, double t) {
    final y = t * size.height;
    final paint = Paint()
      ..color = _pink.withValues(alpha: 0.55)
      ..strokeWidth = 1.5;
    const dash = 7.0;
    const gap = 5.0;
    for (var x = 0.0; x < size.width; x += dash + gap) {
      canvas.drawLine(Offset(x, y), Offset(min(x + dash, size.width), y), paint);
    }
  }

  @override
  bool shouldRepaint(CyberLogoPainter oldDelegate) => false;
}
