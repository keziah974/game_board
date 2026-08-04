import 'package:flutter/material.dart';

import 'nova_logo_painter.dart';

/// Logo animé du thème Nova (bannière 320x80).
///
/// L'animation boucle en 3 s : scintillement des étoiles, pulsation de
/// la flamme de la fusée, défilement de la traînée et rotation des
/// étoiles à 4 branches.
class NovaLogo extends StatefulWidget {
  const NovaLogo({super.key, this.width = 320, this.height = 80});

  final double width;
  final double height;

  @override
  State<NovaLogo> createState() => _NovaLogoState();
}

class _NovaLogoState extends State<NovaLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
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
      painter: NovaLogoPainter(animation: _controller),
    );
  }
}
