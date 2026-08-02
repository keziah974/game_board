import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/theme/theme_model.dart';
import '../../../../shared/enums/difficulty.dart';
import '../../../../shared/enums/game_type.dart';
import '../../../../shared/enums/player.dart';
import '../../../../shared/widgets/bot_thinking_overlay.dart';
import '../../../../shared/widgets/game_over_dialog.dart';
import '../../../../shared/widgets/player_banner.dart';
import '../../../../shared/widgets/themed_background.dart';
import '../widgets/checkers_board.dart';

/// Écran de partie des dames (UI mock : l'état du jeu sera fourni par le
/// CheckersBloc du back — voir ai_logs/front_checkers.md).
class CheckersGameScreen extends StatefulWidget {
  const CheckersGameScreen({
    super.key,
    required this.gameType,
    required this.mode,
    this.difficulty,
    this.camp,
  });

  final GameType gameType;

  /// 'onePlayer' ou 'twoPlayers'.
  final String mode;
  final Difficulty? difficulty;
  final Player? camp;

  @override
  State<CheckersGameScreen> createState() => _CheckersGameScreenState();
}

class _CheckersGameScreenState extends State<CheckersGameScreen> {
  // --- Données mock, à remplacer par le CheckersBloc ---
  final Map<String, String> _mockPieces = {
    'r1c1': 'b', 'r1c3': 'b', 'r1c5': 'b',
    'r2c0': 'b', 'r2c2': 'b', 'r2c4': 'b',
    'r7c0': 'w', 'r7c2': 'w', 'r7c4': 'w',
    'r8c1': 'w', 'r8c3': 'W',
  };
  String? _selectedCell = 'r8c3';
  List<String> _validMoves = ['r7c2', 'r7c4'];
  List<String> _mandatoryCaptures = ['r8c3'];
  // final tant que le CheckersBloc ne pilote pas l'état (mock).
  final bool _isBotThinking = false;
  String _currentPlayer = 'Joueur 1';
  final int _scoreJ1 = 0;
  final int _scoreJ2 = 0;
  final Map<String, String> _mockUser1 = {'pseudo': 'Joueur1', 'avatar': 'J'};
  final Map<String, String> _mockUser2 = {'pseudo': 'Bot', 'avatar': 'B'};
  // -----------------------------------------------------

  /// Mock : sélectionne la pièce tappée. Les coups valides et prises
  /// obligatoires viendront du CheckersEngine.
  void _onPieceTapped(String cell) {
    setState(() {
      _selectedCell = cell;
      // Mock statique : seuls les coups de la dame r8c3 sont connus.
      _validMoves = cell == 'r8c3' ? ['r7c2', 'r7c4'] : [];
    });
  }

  /// Mock : déplace la pièce sélectionnée pour démontrer l'animation
  /// (la case d'arrivée occupée simule une prise → fondu). Le vrai coup
  /// passera par le CheckersBloc.
  void _onMoveTapped(String cell) {
    final from = _selectedCell;
    if (from == null || !_mockPieces.containsKey(from)) return;
    setState(() {
      final code = _mockPieces.remove(from)!;
      _mockPieces[cell] = code;
      _selectedCell = null;
      _validMoves = [];
      _mandatoryCaptures = [];
      _currentPlayer =
          _currentPlayer == 'Joueur 1' ? 'Joueur 2' : 'Joueur 1';
    });
  }

  void _confirmForfeit(AppColors colors, AppTypography typography) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.primary.withValues(alpha: 0.4)),
        ),
        title: Text('Abandonner ?', style: typography.displayMedium),
        content: Text(
          'La partie en cours sera perdue.',
          style: typography.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'Continuer la partie',
              style: typography.bodyMedium.copyWith(color: colors.primary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.go('/home');
            },
            child: Text(
              'Abandonner',
              style: typography.bodyMedium.copyWith(color: colors.accent),
            ),
          ),
        ],
      ),
    );
  }

  void _showDebugGameOver() {
    GameOverDialog.show(
      context,
      winnerName: _mockUser1['pseudo'],
      player1Name: _mockUser1['pseudo']!,
      player2Name: _mockUser2['pseudo']!,
      score1: _scoreJ1 + 1,
      score2: _scoreJ2,
      onReplay: () {
        // Mock : le vrai reset viendra du CheckersBloc.
        setState(() {
          _selectedCell = null;
          _validMoves = [];
          _mandatoryCaptures = [];
          _currentPlayer = 'Joueur 1';
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final typography = AppTypography.of(themeType);

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text('Dames', style: typography.displayMedium),
            leading: IconButton(
              onPressed: () => _confirmForfeit(colors, typography),
              tooltip: 'Abandonner',
              icon: Icon(Icons.close, color: colors.textPrimary),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showDebugGameOver,
            backgroundColor: colors.secondary,
            label: Text(
              'Simuler GameOver',
              style: typography.bodyMedium.copyWith(
                color: colors.textPrimary,
              ),
            ),
            icon: Icon(Icons.bug_report, color: colors.textPrimary),
          ),
          body: ThemedBackground(
            child: Stack(
              children: [
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 56),
                        PlayerBanner(
                          pseudo: _mockUser1['pseudo']!,
                          avatarInitial: _mockUser1['avatar']!,
                          score: _scoreJ1,
                          isActive: _currentPlayer == 'Joueur 1',
                        ),
                        Expanded(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: CheckersBoard(
                                pieces: _mockPieces,
                                selectedCell: _selectedCell,
                                validMoves: _validMoves,
                                mandatoryCaptures: _mandatoryCaptures,
                                onPieceTapped: _onPieceTapped,
                                onMoveTapped: _onMoveTapped,
                              ),
                            ),
                          ),
                        ),
                        PlayerBanner(
                          pseudo: _mockUser2['pseudo']!,
                          avatarInitial: _mockUser2['avatar']!,
                          score: _scoreJ2,
                          isActive: _currentPlayer != 'Joueur 1',
                        ),
                      ],
                    ),
                  ),
                ),
                if (_isBotThinking) const BotThinkingOverlay(),
              ],
            ),
          ),
        );
      },
    );
  }
}
