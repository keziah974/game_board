import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_cubit.dart';
import '../../core/theme/theme_model.dart';
import 'confetti_rain_painter.dart';
import 'themed_button.dart';

/// Feuille de fin de partie qui glisse depuis le bas : vainqueur (ou match
/// nul), score de session, boutons "Rejouer" et "Menu".
///
/// Le plateau reste visible au-dessus ; en cas de victoire, une pluie de
/// confettis discrète tombe sur la zone du plateau.
///
/// La feuille se glisse vers le bas pour dégager le plateau et se remonte
/// ensuite, soit en la tirant vers le haut, soit en touchant sa poignée.
/// Elle n'est jamais fermée par le geste : seuls "Rejouer" et "Menu" la
/// referment, pour ne pas laisser le joueur sans issue.
class GameOverBottomSheet extends StatefulWidget {
  const GameOverBottomSheet({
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

  /// Appelé après fermeture de la feuille quand "Rejouer" est choisi.
  final VoidCallback onReplay;

  /// Hauteur du panneau, hors zone laissée au plateau.
  static const double panelHeight = 280;

  /// Hauteur restant visible quand la feuille est repliée vers le bas :
  /// la poignée reste attrapable pour la remonter.
  static const double peekHeight = 64;

  /// Affiche la feuille par-dessus l'écran de jeu.
  ///
  /// [vsync] sert à cadencer la transition d'ouverture (300 ms) ; le
  /// contrôleur créé ici est libéré à la fermeture.
  static Future<void> show(
    BuildContext context, {
    required TickerProvider vsync,
    required String? winnerName,
    required String player1Name,
    required String player2Name,
    required int score1,
    required int score2,
    required VoidCallback onReplay,
  }) async {
    final transitionController = BottomSheet.createAnimationController(vsync)
      ..duration = const Duration(milliseconds: 300)
      ..reverseDuration = const Duration(milliseconds: 200);

    await showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      // Le plateau doit rester entièrement visible au-dessus.
      barrierColor: Colors.transparent,
      transitionAnimationController: transitionController,
      builder: (_) => GameOverBottomSheet(
        winnerName: winnerName,
        player1Name: player1Name,
        player2Name: player2Name,
        score1: score1,
        score2: score2,
        onReplay: onReplay,
      ),
    );

    // showModalBottomSheet rend la main dès le pop, alors que l'animation
    // de fermeture tourne encore : libérer le contrôleur maintenant
    // figerait la route. On attend qu'elle soit retombée à zéro.
    if (transitionController.isDismissed) {
      transitionController.dispose();
      return;
    }
    void onStatusChange(AnimationStatus status) {
      if (status != AnimationStatus.dismissed) return;
      transitionController.removeStatusListener(onStatusChange);
      // Hors du cycle de notification, sinon dispose() lève.
      scheduleMicrotask(transitionController.dispose);
    }

    transitionController.addStatusListener(onStatusChange);
  }

  @override
  State<GameOverBottomSheet> createState() => _GameOverBottomSheetState();
}

class _GameOverBottomSheetState extends State<GameOverBottomSheet>
    with TickerProviderStateMixin {
  late final AnimationController _confettiController;

  /// Position du panneau : 0 = déployé, 1 = replié sur sa poignée.
  /// La feuille n'est jamais fermée, on peut toujours la remonter.
  late final AnimationController _dragController;

  bool get _isWin => widget.winnerName != null;

  /// Course disponible entre l'état déployé et l'état replié.
  static double get _dragRange =>
      GameOverBottomSheet.panelHeight - GameOverBottomSheet.peekHeight;

  @override
  void initState() {
    super.initState();
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    // Pas de confettis sur un match nul.
    if (_isWin) _confettiController.forward();

    _dragController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _dragController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _dragController.value += details.primaryDelta! / _dragRange;
  }

  /// Aimante vers l'état le plus proche, en tenant compte de l'élan.
  void _onDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() > 300) {
      // Geste franc : on suit sa direction.
      velocity > 0 ? _dragController.forward() : _dragController.reverse();
      return;
    }
    _dragController.value > 0.5
        ? _dragController.forward()
        : _dragController.reverse();
  }

  /// Un appui sur la poignée repliée redéploie la feuille.
  void _onHandleTap() {
    if (_dragController.value > 0) _dragController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    // Animation de la route : pilote le fondu, en parallèle du glissement
    // fourni par la BottomSheet elle-même.
    final routeAnimation =
        ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation;

    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final typography = AppTypography.of(themeType);

        return Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            // Zone du plateau : laissée transparente, reçoit les confettis.
            Expanded(
              child: IgnorePointer(
                child: _isWin
                    ? AnimatedBuilder(
                        animation: _confettiController,
                        builder: (context, _) => CustomPaint(
                          size: Size.infinite,
                          painter: ConfettiRainPainter(
                            progress: _confettiController.value,
                            colors: [
                              colors.primary,
                              colors.secondary,
                              colors.accent,
                              colors.winHighlight,
                            ],
                          ),
                        ),
                      )
                    : const SizedBox.expand(),
              ),
            ),
            FadeTransition(
              opacity: CurvedAnimation(
                parent: routeAnimation,
                curve: Curves.easeOut,
              ),
              child: GestureDetector(
                onVerticalDragUpdate: _onDragUpdate,
                onVerticalDragEnd: _onDragEnd,
                onTap: _onHandleTap,
                child: AnimatedBuilder(
                  animation: _dragController,
                  builder: (context, child) => Transform.translate(
                    // Replié, le panneau descend hors écran en ne
                    // laissant dépasser que sa poignée.
                    offset: Offset(0, _dragController.value * _dragRange),
                    child: child,
                  ),
                  child: _buildPanel(context, colors, typography),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPanel(
    BuildContext context,
    AppColors colors,
    AppTypography typography,
  ) {
    final title = widget.winnerName == null
        ? 'Match nul !'
        : '${widget.winnerName} a gagné !';

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        // Flou léger : adoucit le plateau juste derrière le panneau.
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          height: GameOverBottomSheet.panelHeight,
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.95),
            border: Border(
              top: BorderSide(
                color: colors.primary.withValues(alpha: 0.4),
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Barre de drag décorative.
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: colors.primary.withValues(alpha: 0.4),
                ),
              ),
              const Spacer(),
              Text(
                title,
                style: typography.displayMedium.copyWith(
                  color: colors.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                '${widget.player1Name} ${widget.score1}'
                ' — '
                '${widget.score2} ${widget.player2Name}',
                style: typography.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              // FittedBox : évite tout débordement horizontal sur les
              // écrans étroits (375 px).
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ThemedButton.primary(
                      label: 'Rejouer',
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onReplay();
                      },
                    ),
                    const SizedBox(width: 16),
                    ThemedButton.secondary(
                      label: 'Menu',
                      onPressed: () {
                        Navigator.of(context).pop();
                        context.go('/home');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
