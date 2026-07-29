import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/theme/theme_model.dart';

/// Fond d'écran animé selon le thème actuel :
/// - Cyber : grille de points animée
/// - Ember : dégradé brun avec vignette sombre sur les bords
/// - Nova  : 100 étoiles qui scintillent
class ThemedBackground extends StatefulWidget {
  const ThemedBackground({super.key, this.child});

  final Widget? child;

  @override
  State<ThemedBackground> createState() => _ThemedBackgroundState();
}

class _ThemedBackgroundState extends State<ThemedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    final random = Random(42);
    _stars = List.generate(100, (_) => _Star.random(random));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);

        final Widget background;
        switch (themeType) {
          case AppThemeType.cyber:
            background = AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: _DotGridPainter(
                  color: colors.primary,
                  progress: _controller.value,
                ),
                size: Size.infinite,
              ),
            );
          case AppThemeType.ember:
            background = DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: [
                    colors.surface,
                    colors.background,
                    Colors.black.withValues(alpha: 0.9),
                  ],
                  stops: const [0.0, 0.65, 1.0],
                ),
              ),
              child: const SizedBox.expand(),
            );
          case AppThemeType.nova:
            background = AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: _StarFieldPainter(
                  stars: _stars,
                  color: colors.textPrimary,
                  progress: _controller.value,
                ),
                size: Size.infinite,
              ),
            );
        }

        return Container(
          color: colors.background,
          child: Stack(
            fit: StackFit.expand,
            children: [
              background,
              if (widget.child != null) widget.child!,
            ],
          ),
        );
      },
    );
  }
}

/// Grille de points dont l'opacité ondule au fil du temps (thème Cyber).
class _DotGridPainter extends CustomPainter {
  _DotGridPainter({required this.color, required this.progress});

  final Color color;
  final double progress;

  static const double _spacing = 36;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final phase = progress * 2 * pi;
    for (double x = _spacing / 2; x < size.width; x += _spacing) {
      for (double y = _spacing / 2; y < size.height; y += _spacing) {
        final wave = sin(phase + (x + y) / 80);
        final opacity = 0.08 + 0.10 * (wave + 1) / 2;
        paint.color = color.withValues(alpha: opacity);
        canvas.drawCircle(Offset(x, y), 1.6, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _Star {
  const _Star({
    required this.dx,
    required this.dy,
    required this.radius,
    required this.phase,
  });

  factory _Star.random(Random random) => _Star(
        dx: random.nextDouble(),
        dy: random.nextDouble(),
        radius: 0.5 + random.nextDouble() * 1.5,
        phase: random.nextDouble() * 2 * pi,
      );

  final double dx;
  final double dy;
  final double radius;
  final double phase;
}

/// Champ de 100 étoiles scintillantes (thème Nova).
class _StarFieldPainter extends CustomPainter {
  _StarFieldPainter({
    required this.stars,
    required this.color,
    required this.progress,
  });

  final List<_Star> stars;
  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final phase = progress * 2 * pi;
    for (final star in stars) {
      final twinkle = (sin(phase + star.phase) + 1) / 2;
      paint.color = color.withValues(alpha: 0.15 + 0.75 * twinkle);
      canvas.drawCircle(
        Offset(star.dx * size.width, star.dy * size.height),
        star.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StarFieldPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
