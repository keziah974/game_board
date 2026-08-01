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
import '../widgets/connect4_board.dart';

/// Écran de partie du Puissance 4 (UI mock : l'état du jeu sera fourni par
/// le Connect4Bloc du back — voir ai_logs/front_connect4.md).
class Connect4GameScreen extends StatefulWidget {
  const Connect4GameScreen({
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
  State<Connect4GameScreen> createState() => _Connect4GameScreenState();
}

class _Connect4GameScreenState extends State<Connect4GameScreen> {
  // --- Données mock, à remplacer par le Connect4Bloc ---
  final List<List<int>> _mockGrid = [
    [0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 1, 0, 0, 0],
    [0, 0, 1, 2, 0, 0, 0],
    [0, 1, 2, 2, 1, 0, 0],
    [1, 2, 1, 2, 2, 1, 0],
  ];
  final List<int>? _winningCells = null; // ex : [35, 29, 23, 17]
  // final tant que le Connect4Bloc ne pilote pas l'état (mock).
  final bool _isBotThinking = false;
  String _currentPlayer = 'Joueur 1';
  final int _scoreJ1 = 0;
  final int _scoreJ2 = 0;
  final Map<String, String> _mockUser1 = {'pseudo': 'Joueur1', 'avatar': 'J'};
  final Map<String, String> _mockUser2 = {'pseudo': 'Bot', 'avatar': 'B'};
  int _nextValue = 1;
  // -----------------------------------------------------

  /// Mock : fait tomber un jeton dans la colonne et alterne le joueur
  /// actif, pour démontrer l'animation de chute. Le vrai coup passera
  /// par le Connect4Bloc.
  void _onColumnTapped(int column) {
    for (var row = _mockGrid.length - 1; row >= 0; row--) {
      if (_mockGrid[row][column] == 0) {
        setState(() {
          _mockGrid[row][column] = _nextValue;
          _nextValue = _nextValue == 1 ? 2 : 1;
          _currentPlayer =
              _currentPlayer == 'Joueur 1' ? 'Joueur 2' : 'Joueur 1';
        });
        return;
      }
    }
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
        // Mock : le vrai reset viendra du Connect4Bloc.
        setState(() {
          for (final row in _mockGrid) {
            row.fillRange(0, row.length, 0);
          }
          _nextValue = 1;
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
            title: Text('Puissance 4', style: typography.displayMedium),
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
                              child: Connect4Board(
                                grid: _mockGrid,
                                winningCells: _winningCells,
                                onColumnTapped: _onColumnTapped,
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
