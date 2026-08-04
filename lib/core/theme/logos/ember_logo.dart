import 'dart:math';

import 'package:flutter/material.dart';

import 'ember_logo_painter.dart';

/// Logo animé du thème Ember (bannière 320x80).
///
/// L'animation boucle en 5 s : pousse du lierre, oscillation des herbes,
/// chute des feuilles d'or, et légère respiration du logo entier.
class EmberLogo extends StatefulWidget {
  const EmberLogo({super.key, this.width = 320, this.height = 80});

  final double width;
  final double height;

  @override
  State<EmberLogo> createState() => _EmberLogoState();
}

class _EmberLogoState extends State<EmberLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Respiration : un aller-retour complet par boucle.
        final breathe = 1.0 + 0.01 * (1 - cos(2 * pi * _controller.value));
        return Transform.scale(scale: breathe, child: child);
      },
      child: CustomPaint(
        size: Size(widget.width, widget.height),
        painter: EmberLogoPainter(animation: _controller),
      ),
    );
  }
}
