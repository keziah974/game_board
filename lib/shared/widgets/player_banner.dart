import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_cubit.dart';
import '../../core/theme/theme_model.dart';
import 'bot_thinking_bubble.dart';
import 'robot_head.dart';

/// Bannière d'un joueur en partie : avatar, pseudo, score de session.
///
/// L'indicateur de tour actif dépend du thème :
/// - Cyber : bordure primary pulsante
/// - Ember : bordure dorée + ombre chaude
/// - Nova  : lueur primary
/// Inactif : opacité 0.5.
class PlayerBanner extends StatefulWidget {
  const PlayerBanner({
    super.key,
    required this.pseudo,
    required this.avatarInitial,
    required this.score,
    required this.isActive,
    this.isBot = false,
    this.isBotThinking = false,
  });

  final String pseudo;
  final String avatarInitial;
  final int score;
  final bool isActive;

  /// Affiche une tête de robot au lieu de l'initiale.
  final bool isBot;

  /// Affiche la bulle « réflexion » à côté de l'avatar du bot.
  final bool isBotThinking;

  @override
  State<PlayerBanner> createState() => _PlayerBannerState();
}

class _PlayerBannerState extends State<PlayerBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  BoxDecoration _activeDecoration(
    AppThemeType themeType,
    AppColors colors,
    double pulse,
  ) {
    final radius = BorderRadius.circular(16);
    switch (themeType) {
      case AppThemeType.cyber:
        // Bordure pulsante : l'alpha oscille avec le controller.
        return BoxDecoration(
          borderRadius: radius,
          color: colors.surface.withValues(alpha: 0.6),
          border: Border.all(
            color: colors.primary.withValues(alpha: 0.35 + 0.65 * pulse),
            width: 2,
          ),
        );
      case AppThemeType.ember:
        return BoxDecoration(
          borderRadius: radius,
          color: colors.surface,
          border: Border.all(color: colors.primary, width: 2),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        );
      case AppThemeType.nova:
        return BoxDecoration(
          borderRadius: radius,
          color: colors.surface.withValues(alpha: 0.6),
          border: Border.all(color: colors.primary.withValues(alpha: 0.5)),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.3),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        );
    }
  }

  BoxDecoration _inactiveDecoration(AppColors colors) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      color: colors.surface.withValues(alpha: 0.6),
      border: Border.all(
        color: colors.textSecondary.withValues(alpha: 0.25),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final typography = AppTypography.of(themeType);

        return AnimatedOpacity(
          opacity: widget.isActive ? 1.0 : 0.5,
          duration: const Duration(milliseconds: 200),
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: widget.isActive
                    ? _activeDecoration(
                        themeType,
                        colors,
                        _pulseController.value,
                      )
                    : _inactiveDecoration(colors),
                child: child,
              );
            },
            child: Row(
              children: [
                if (widget.isBot)
                  const SizedBox(
                    width: 40,
                    height: 40,
                    child: RobotHead(),
                  )
                else
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: colors.primary,
                    child: Text(
                      widget.avatarInitial,
                      style: typography.labelLarge.copyWith(
                        color: colors.background,
                      ),
                    ),
                  ),
                // Bulle de réflexion : uniquement quand c'est au bot de
                // jouer et qu'il calcule son coup.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: widget.isBot && widget.isBotThinking
                      ? const Padding(
                          padding: EdgeInsets.only(left: 6),
                          child: BotThinkingBubble(),
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.pseudo,
                    style: typography.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${widget.score}',
                  style: typography.displayMedium.copyWith(
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
