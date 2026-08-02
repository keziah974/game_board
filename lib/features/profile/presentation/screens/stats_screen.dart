import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/theme/theme_model.dart';
import '../../../../shared/widgets/themed_background.dart';
import '../../../../shared/widgets/themed_card.dart';

/// Écran des statistiques détaillées par jeu et difficulté.
///
/// Données mock en attendant le branchement Firestore
/// (voir ai_logs/front_profile.md).
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  static const List<Map<String, Object>> mockScores = [
    {'game': 'Morpion', 'difficulty': 'Facile', 'wins': 8, 'losses': 2},
    {'game': 'Morpion', 'difficulty': 'Difficile', 'wins': 1, 'losses': 9},
    {'game': 'Puissance 4', 'difficulty': 'Moyen', 'wins': 5, 'losses': 4},
    {'game': 'Dames', 'difficulty': 'Facile', 'wins': 3, 'losses': 3},
  ];

  /// Mock : les nuls ne sont pas détaillés par ligne, total global factice.
  static const int mockDraws = 3;

  @override
  Widget build(BuildContext context) {
    final totalWins = mockScores.fold<int>(
      0,
      (sum, score) => sum + (score['wins']! as int),
    );
    final totalLosses = mockScores.fold<int>(
      0,
      (sum, score) => sum + (score['losses']! as int),
    );

    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final typography = AppTypography.of(themeType);

        return Scaffold(
          body: ThemedBackground(
            child: SafeArea(
              child: Padding(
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
                    _TotalsRow(
                      wins: totalWins,
                      losses: totalLosses,
                      draws: mockDraws,
                      colors: colors,
                      typography: typography,
                    ),
                    const SizedBox(height: 32),
                    Text('Par jeu', style: typography.displayMedium),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.separated(
                        itemCount: mockScores.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final score = mockScores[index];
                          return _ScoreCard(
                            game: score['game']! as String,
                            difficulty: score['difficulty']! as String,
                            wins: score['wins']! as int,
                            losses: score['losses']! as int,
                            colors: colors,
                            typography: typography,
                          );
                        },
                      ),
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

/// Ligne du tableau : jeu x difficulté, bilan et ratio de victoires.
class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.game,
    required this.difficulty,
    required this.wins,
    required this.losses,
    required this.colors,
    required this.typography,
  });

  final String game;
  final String difficulty;
  final int wins;
  final int losses;
  final AppColors colors;
  final AppTypography typography;

  @override
  Widget build(BuildContext context) {
    final total = wins + losses;
    final ratio = total == 0 ? 0.0 : wins / total;

    return ThemedCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  game,
                  style: typography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: colors.primary.withValues(alpha: 0.15),
                ),
                child: Text(
                  difficulty,
                  style: typography.bodyMedium.copyWith(
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '$wins V',
                style: typography.bodyMedium.copyWith(
                  color: colors.winHighlight,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$losses D',
                style: typography.bodyMedium.copyWith(color: colors.accent),
              ),
              const Spacer(),
              Text(
                '${(ratio * 100).round()} %',
                style: typography.bodyMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              color: colors.primary,
              backgroundColor: colors.background.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}
