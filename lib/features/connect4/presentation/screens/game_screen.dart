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
import '../../../../shared/widgets/game_over_bottom_sheet.dart';
import '../../../../shared/widgets/player_banner.dart';
import '../../../../shared/widgets/themed_background.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../profile_stats/domain/repositories/profile_stats_repository.dart';
import '../../data/engine/connect4_engine.dart';
import '../bloc/connect4_bloc.dart';
import '../bloc/connect4_event.dart';
import '../bloc/connect4_state.dart';
import '../widgets/connect4_board.dart';

/// Écran de partie du Puissance 4 raccordé au Connect4Bloc
class Connect4GameScreen extends StatelessWidget {
  const Connect4GameScreen({
    super.key,
    required this.gameType,
    required this.mode,
    this.difficulty,
    this.camp,
  });

  final GameType gameType;
  final String mode;
  final Difficulty? difficulty;
  final Player? camp;

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final currentUser = authState is Authenticated ? authState.user : null;
    final isOnePlayer = mode == 'onePlayer';
    final humanCamp = camp ?? Player.player1;
    final currentDifficulty = difficulty ?? Difficulty.easy;

    ProfileStatsRepository? statsRepo;
    try {
      statsRepo = context.read<ProfileStatsRepository>();
    } catch (_) {}

    return BlocProvider<Connect4Bloc>(
      create: (context) => Connect4Bloc(
        gameEngine: Connect4Engine(),
        profileStatsRepository: statsRepo,
      )..add(
          Connect4Started(
            isOnePlayer: isOnePlayer,
            difficulty: currentDifficulty,
            humanPlayer: humanCamp,
            userId: currentUser?.id,
          ),
        ),
      child: _Connect4GameView(
        isOnePlayer: isOnePlayer,
        difficulty: currentDifficulty,
        humanCamp: humanCamp,
        userName: currentUser?.displayName,
      ),
    );
  }
}

class _Connect4GameView extends StatefulWidget {
  const _Connect4GameView({
    required this.isOnePlayer,
    required this.difficulty,
    required this.humanCamp,
    this.userName,
  });

  final bool isOnePlayer;
  final Difficulty difficulty;
  final Player humanCamp;
  final String? userName;

  @override
  State<_Connect4GameView> createState() => _Connect4GameViewState();
}

class _Connect4GameViewState extends State<_Connect4GameView>
    with TickerProviderStateMixin {
  bool _dialogShowing = false;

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

  void _handleGameOver(
    BuildContext context,
    Connect4State state,
    String p1Name,
    String p2Name,
  ) {
    if (_dialogShowing) return;
    _dialogShowing = true;

    String? winnerName;
    if (state.gameResult.winner == Player.player1) {
      winnerName = p1Name;
    } else if (state.gameResult.winner == Player.player2) {
      winnerName = p2Name;
    } else {
      winnerName = null; // Match nul
    }

    GameOverBottomSheet.show(
      context,
      vsync: this,
      winnerName: winnerName,
      player1Name: p1Name,
      player2Name: p2Name,
      score1: state.scoreP1,
      score2: state.scoreP2,
      onReplay: () {
        _dialogShowing = false;
        context.read<Connect4Bloc>().add(const Connect4Reset());
      },
    ).then((_) {
      _dialogShowing = false;
    });
  }

  String _getDifficultyLabel(Difficulty diff) {
    switch (diff) {
      case Difficulty.easy:
        return 'Facile';
      case Difficulty.medium:
        return 'Moyen';
      case Difficulty.hard:
        return 'Difficile';
    }
  }

  @override
  Widget build(BuildContext context) {
    final loggedInUser =
        (widget.userName != null && widget.userName!.isNotEmpty)
            ? widget.userName!
            : 'Joueur';
    final loggedInAvatar =
        loggedInUser.isNotEmpty ? loggedInUser[0].toUpperCase() : 'J';

    String p1Name;
    String p1Avatar;
    String p2Name;
    String p2Avatar;

    // En solo, le bot occupe le camp que le joueur humain n'a pas choisi.
    final p1IsBot = widget.isOnePlayer && widget.humanCamp == Player.player2;
    final p2IsBot = widget.isOnePlayer && !p1IsBot;

    if (widget.isOnePlayer) {
      final diffLabel = _getDifficultyLabel(widget.difficulty);
      if (widget.humanCamp == Player.player2) {
        p1Name = 'Bot ($diffLabel)';
        p1Avatar = 'B';
        p2Name = loggedInUser;
        p2Avatar = loggedInAvatar;
      } else {
        p1Name = loggedInUser;
        p1Avatar = loggedInAvatar;
        p2Name = 'Bot ($diffLabel)';
        p2Avatar = 'B';
      }
    } else {
      p1Name = loggedInUser;
      p1Avatar = loggedInAvatar;
      p2Name = 'Joueur 2';
      p2Avatar = '2';
    }

    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final typography = AppTypography.of(themeType);

        return BlocListener<Connect4Bloc, Connect4State>(
          listener: (context, state) {
            if (state.isGameOver) {
              _handleGameOver(context, state, p1Name, p2Name);
            }
          },
          child: BlocBuilder<Connect4Bloc, Connect4State>(
            builder: (context, state) {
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
                                pseudo: p1Name,
                                avatarInitial: p1Avatar,
                                score: state.scoreP1,
                                isActive: state.currentPlayer == Player.player1,
                                isBot: p1IsBot,
                                isBotThinking: state.isBotThinking,
                              ),
                              Expanded(
                                child: Center(
                                  child: LayoutBuilder(
                                    builder: (context, constraints) {
                                      final maxWidth = constraints.maxWidth;
                                      final maxHeight = constraints.maxHeight;
                                      final boardWidth =
                                          (maxWidth < maxHeight * 7 / 6)
                                              ? maxWidth
                                              : (maxHeight * 7 / 6 - 32);

                                      return SizedBox(
                                        width: boardWidth.clamp(260.0, 520.0),
                                        child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Connect4Board(
                                            grid: state.displayGrid,
                                            winningCells:
                                                state.gameResult.winningCells,
                                            onColumnTapped: (col) {
                                              context.read<Connect4Bloc>().add(
                                                    Connect4ColumnTapped(col),
                                                  );
                                            },
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              PlayerBanner(
                                pseudo: p2Name,
                                avatarInitial: p2Avatar,
                                score: state.scoreP2,
                                isActive: state.currentPlayer == Player.player2,
                                isBot: p2IsBot,
                                isBotThinking: state.isBotThinking,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
