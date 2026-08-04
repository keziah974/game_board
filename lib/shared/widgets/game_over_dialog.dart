import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_cubit.dart';
import '../../core/theme/theme_model.dart';
import 'confetti_painter.dart';
import 'themed_button.dart';

/// Dialogue de fin de partie : vainqueur (ou match nul), score de session,
/// boutons "Rejouer" et "Menu". Entrée animée en scale + fade.
class GameOverDialog extends StatefulWidget {
  const GameOverDialog({
    super.key,
    required this.winnerName,
    required this.player1Name,
    required this.player2Name,
    required this.score1,
    required this.score2,
    required this.onReplay,
  });

  /// Nom du vainqueur, ou null pour un match nul.
  final String? winnerName;
  final String player1Name;
  final String player2Name;
  final int score1;
  final int score2;

  /// Appelé après fermeture du dialogue quand "Rejouer" est choisi.
  final VoidCallback onReplay;

  /// Affiche le dialogue par-dessus l'écran de jeu.
  static Future<void> show(
    BuildContext context, {
    required String? winnerName,
    required String player1Name,
    required String player2Name,
    required int score1,
    required int score2,
    required VoidCallback onReplay,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => GameOverDialog(
        winnerName: winnerName,
        player1Name: player1Name,
        player2Name: player2Name,
        score1: score1,
        score2: score2,
        onReplay: onReplay,
      ),
    );
  }

  @override
  State<GameOverDialog> createState() => _GameOverDialogState();
}

class _GameOverDialogState extends State<GameOverDialog>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _confettiController;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    // Confettis : une seule passe d'une seconde à l'ouverture.
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final typography = AppTypography.of(themeType);
        final title = widget.winnerName == null
            ? 'Match nul !'
            : '${widget.winnerName} a gagné !';

        return Stack(
          children: [
            // Flou de l'écran de jeu derrière le dialogue.
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: ColoredBox(
                  color: colors.background.withValues(alpha: 0.25),
                ),
              ),
            ),
            // Confettis : décoratifs, ne captent pas les clics.
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _confettiController,
                  builder: (context, _) => CustomPaint(
                    painter: ConfettiPainter(
                      progress: _confettiController.value,
                      colors: [
                        colors.primary,
                        colors.secondary,
                        colors.accent,
                        colors.winHighlight,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Dialog(
              backgroundColor: Colors.transparent,
              child: FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: colors.surface,
                      border: Border.all(
                        color: colors.primary.withValues(alpha: 0.5),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: colors.primary.withValues(alpha: 0.2),
                          blurRadius: 24,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.winnerName == null
                              ? Icons.handshake
                              : Icons.emoji_events,
                          size: 48,
                          color: widget.winnerName == null
                              ? colors.textSecondary
                              : colors.winHighlight,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          title,
                          style: typography.displayMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${widget.player1Name} ${widget.score1}'
                          ' — '
                          '${widget.score2} ${widget.player2Name}',
                          style: typography.bodyLarge,
                        ),
                        const SizedBox(height: 24),
                        // FittedBox : évite l'overflow horizontal des deux
                        // boutons sur écrans étroits (375 px).
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ThemedButton.secondary(
                                label: 'Menu',
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  context.go('/home');
                                },
                              ),
                              const SizedBox(width: 16),
                              ThemedButton.primary(
                                label: 'Rejouer',
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  widget.onReplay();
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
