import 'package:flutter/material.dart';

import 'cyber_logo_painter.dart';

/// Logo animé du thème Cyber (bannière 320x80).
///
/// L'animation boucle en 4 s : tracé progressif du circuit dans le "G",
/// descente de la ligne de scan, clignotement des nœuds et glitch bref
/// du texte.
class CyberLogo extends StatefulWidget {
  const CyberLogo({super.key, this.width = 320, this.height = 80});

  final double width;
  final double height;

  @override
  State<CyberLogo> createState() => _CyberLogoState();
}

class _CyberLogoState extends State<CyberLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(widget.width, widget.height),
      painter: CyberLogoPainter(animation: _controller),
    );
  }
}
