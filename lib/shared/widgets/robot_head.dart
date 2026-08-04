import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_cubit.dart';
import '../../core/theme/theme_model.dart';
import 'robot_head_painter.dart';

/// Avatar du bot : tête de robot 40x40 dessinée au Canvas, dont les yeux
/// clignotent brièvement (150 ms) toutes les 2 s.
class RobotHead extends StatefulWidget {
  const RobotHead({super.key, this.size = 40});

  final double size;

  @override
  State<RobotHead> createState() => _RobotHeadState();
}

class _RobotHeadState extends State<RobotHead>
    with SingleTickerProviderStateMixin {
  /// Cycle complet : 2 s, dont les 150 dernières ms sont le clignement.
  static const Duration _cycle = Duration(seconds: 2);
  static const double _blinkFraction = 0.15 / 2;

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _cycle)..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 1.0 yeux ouverts, 0.0 au creux du clignement.
  double get _blink {
    final t = _controller.value;
    if (t < 1 - _blinkFraction) return 1;
    // Fermeture puis réouverture sur la fin du cycle.
    final phase = (t - (1 - _blinkFraction)) / _blinkFraction;
    return (phase < 0.5 ? 1 - phase * 2 : (phase - 0.5) * 2).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              size: Size(widget.size, widget.size),
              painter: RobotHeadPainter(
                eyeColor: colors.primary,
                blink: _blink,
              ),
            );
          },
        );
      },
    );
  }
}
