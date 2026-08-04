import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_cubit.dart';
import '../../core/theme/theme_model.dart';

/// Bouton stylé selon le thème actuel, avec animation de pression (scale 0.95).
///
/// [ThemedButton.primary] : bouton plein.
/// [ThemedButton.secondary] : bouton outline.
class ThemedButton extends StatefulWidget {
  const ThemedButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
  }) : _outlined = false;

  const ThemedButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
  }) : _outlined = true;

  final String label;
  final VoidCallback? onPressed;
  final bool _outlined;

  @override
  State<ThemedButton> createState() => _ThemedButtonState();
}

class _ThemedButtonState extends State<ThemedButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onPressed == null) return;
    setState(() => _pressed = value);
  }

  /// Retour haptique léger, puis exécution de l'action du bouton.
  void _onTap() {
    final onPressed = widget.onPressed;
    if (onPressed == null) return;
    HapticFeedback.lightImpact();
    onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final typography = AppTypography.of(themeType);

        final decoration = widget._outlined
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.primary, width: 2),
              )
            : BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: [colors.primary, colors.secondary],
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              );

        final textStyle = typography.labelLarge.copyWith(
          color: widget._outlined ? colors.primary : colors.background,
        );

        return GestureDetector(
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: widget.onPressed == null ? null : _onTap,
          child: AnimatedScale(
            scale: _pressed ? 0.95 : 1.0,
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOut,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              decoration: decoration,
              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                style: textStyle,
              ),
            ),
          ),
        );
      },
    );
  }
}
