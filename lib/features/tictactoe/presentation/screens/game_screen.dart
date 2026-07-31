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
import '../widgets/tictactoe_board.dart';

/// Écran de partie du morpion (UI mock : l'état du jeu sera fourni par le
/// GameBloc du back — voir ai_logs/front_tictactoe.md).
class TicTacToeGameScreen extends StatefulWidget {
  const TicTacToeGameScreen({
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
  State<TicTacToeGameScreen> createState() => _TicTacToeGameScreenState();
}

class _TicTacToeGameScreenState extends State<TicTacToeGameScreen> {
  // --- Données mock, à remplacer par le GameBloc ---
  final List<List<String?>> _mockGrid = [
    [null, 'X', null],
    ['O', 'X', null],
    [null, null, 'O'],
  ];
  final String? _winner = null;
  final List<int>? _winningLine = null; // ex : [0, 4, 8] pour la diagonale
  // final tant que le GameBloc ne pilote pas l'état (mock).
  final bool _isBotThinking = false;
  String _currentPlayer = 'Joueur 1';
  final int _scoreJ1 = 0;
  final int _scoreJ2 = 0;
  final Map<String, String> _mockUser1 = {'pseudo': 'Joueur1', 'avatar': 'J'};
  final Map<String, String> _mockUser2 = {'pseudo': 'Bot', 'avatar': 'B'};
  String _nextSymbol = 'X';
  // -------------------------------------------------

  /// Mock : pose le prochain symbole et alterne le joueur actif, pour
  /// démontrer les animations. Le vrai coup passera par le GameBloc.
  void _onCellTap(int index) {
    final row = index ~/ 3;
    final col = index % 3;
    if (_mockGrid[row][col] != null) return;
    setState(() {
      _mockGrid[row][col] = _nextSymbol;
      _nextSymbol = _nextSymbol == 'X' ? 'O' : 'X';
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
        // Mock : le vrai reset viendra du GameBloc.
        setState(() {
          for (final row in _mockGrid) {
            row.fillRange(0, 3, null);
          }
          _nextSymbol = 'X';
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
            title: Text('Morpion', style: typography.displayMedium),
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
                              padding: const EdgeInsets.all(12),
                              child: TicTacToeBoard(
                                grid: _mockGrid,
                                winningLine: _winningLine,
                                onCellTap: _onCellTap,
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
                        // Réservé : _winner sera géré par le GameBloc
                        // (ouverture automatique du GameOverDialog).
                        if (_winner != null) const SizedBox.shrink(),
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
