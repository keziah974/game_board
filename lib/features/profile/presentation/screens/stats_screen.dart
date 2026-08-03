import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/theme/theme_model.dart';
import '../../../../shared/enums/game_type.dart';
import '../../../../shared/widgets/themed_background.dart';
import '../../../../shared/widgets/themed_card.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../profile_stats/presentation/cubit/profile_stats_cubit.dart';
import '../../../profile_stats/presentation/cubit/profile_stats_state.dart';

/// Écran des statistiques réelles synchronisées Firestore & Cache Local.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<ProfileStatsCubit>().loadStats(authState.user.id);
    }
  }

  String _getGameTitle(GameType gameType) {
    switch (gameType) {
      case GameType.ticTacToe:
        return 'Morpion';
      case GameType.connect4:
        return 'Puissance 4';
      case GameType.checkers:
        return 'Dames';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final typography = AppTypography.of(themeType);

        return Scaffold(
          body: ThemedBackground(
            child: SafeArea(
              // Scroll : le contenu dépasse la hauteur des petits écrans
              // (ex. iPhone SE 375x667).
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    IconButton(
                      onPressed: () => context.go('/profile'),
                      tooltip: 'Retour',
                      icon: Icon(Icons.arrow_back, color: colors.textPrimary),
                    ),
                    const SizedBox(height: 16),
                    Text('Statistiques', style: typography.displayLarge),
                    const SizedBox(height: 24),
                    BlocBuilder<ProfileStatsCubit, ProfileStatsState>(
                      builder: (context, statsState) {
                        int wins = 0;
                        int losses = 0;
                        int draws = 0;
                        Map<GameType, String> bestScores = const {};

                        if (statsState is ProfileStatsLoaded) {
                          wins = statsState.stats.wins;
                          losses = statsState.stats.losses;
                          draws = statsState.stats.draws;
                          bestScores = statsState.stats.bestScores;
                        }

                        final totalGames = wins + losses + draws;
                        final winRatio = totalGames == 0 ? 0.0 : wins / totalGames;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _TotalsRow(
                              wins: wins,
                              losses: losses,
                              draws: draws,
                              colors: colors,
                              typography: typography,
                            ),
                            const SizedBox(height: 20),
                            // Barre de progression globale du taux de victoire
                            ThemedCard(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Taux de victoire global',
                                        style: typography.bodyMedium.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '${(winRatio * 100).round()} %',
                                        style: typography.bodyMedium.copyWith(
                                          color: colors.primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: winRatio,
                                      minHeight: 8,
                                      color: colors.winHighlight,
                                      backgroundColor:
                                          colors.background.withValues(alpha: 0.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text('Records par jeu', style: typography.displayMedium),
                            const SizedBox(height: 16),
                            _GameRecordCard(
                              gameTitle: _getGameTitle(GameType.ticTacToe),
                              recordText: bestScores[GameType.ticTacToe] ??
                                  'Aucune partie jouée',
                              icon: Icons.grid_3x3,
                              colors: colors,
                              typography: typography,
                            ),
                            const SizedBox(height: 12),
                            _GameRecordCard(
                              gameTitle: _getGameTitle(GameType.connect4),
                              recordText: bestScores[GameType.connect4] ??
                                  'Aucune partie jouée',
                              icon: Icons.view_column,
                              colors: colors,
                              typography: typography,
                            ),
                            const SizedBox(height: 12),
                            _GameRecordCard(
                              gameTitle: _getGameTitle(GameType.checkers),
                              recordText: bestScores[GameType.checkers] ??
                                  'Aucune partie jouée',
                              icon: Icons.casino,
                              colors: colors,
                              typography: typography,
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Total global : victoires / défaites / nuls.
class _TotalsRow extends StatelessWidget {
  const _TotalsRow({
    required this.wins,
    required this.losses,
    required this.draws,
    required this.colors,
    required this.typography,
  });

  final int wins;
  final int losses;
  final int draws;
  final AppColors colors;
  final AppTypography typography;

  @override
  Widget build(BuildContext context) {
    Widget total(String label, int value, Color color) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: colors.surface.withValues(alpha: 0.6),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Column(
            children: [
              Text('$value',
                  style: typography.displayMedium.copyWith(color: color)),
              const SizedBox(height: 2),
              Text(label, style: typography.bodyMedium),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        total('Victoires', wins, colors.winHighlight),
        const SizedBox(width: 12),
        total('Défaites', losses, colors.accent),
        const SizedBox(width: 12),
        total('Nuls', draws, colors.textSecondary),
      ],
    );
  }
}

/// Carte de record individuel par jeu.
class _GameRecordCard extends StatelessWidget {
  const _GameRecordCard({
    required this.gameTitle,
    required this.recordText,
    required this.icon,
    required this.colors,
    required this.typography,
  });

  final String gameTitle;
  final String recordText;
  final IconData icon;
  final AppColors colors;
  final AppTypography typography;

  @override
  Widget build(BuildContext context) {
    final hasRecord = recordText != 'Aucune partie jouée';

    return ThemedCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primary.withValues(alpha: 0.15),
            ),
            child: Icon(icon, color: colors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gameTitle,
                  style: typography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  recordText,
                  style: typography.bodyMedium.copyWith(
                    color: hasRecord ? colors.winHighlight : colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            hasRecord ? Icons.emoji_events : Icons.sports_score,
            color: hasRecord ? colors.winHighlight : colors.textSecondary,
            size: 22,
          ),
        ],
      ),
    );
  }
}
