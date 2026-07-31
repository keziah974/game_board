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
import '../../../../shared/widgets/themed_background.dart';
import '../../../../shared/widgets/themed_card.dart';

/// Écran de choix du camp (couleur / symbole) avant de lancer la partie.
///
/// Attend les paramètres de requête `game` et `difficulty` sur /camp.
class CampSelectionScreen extends StatelessWidget {
  const CampSelectionScreen({
    super.key,
    required this.gameType,
    required this.difficulty,
  });

  final GameType gameType;
  final Difficulty difficulty;

  void _onCampSelected(BuildContext context, Player camp) {
    context.go(
      '/game?game=${gameType.name}'
      '&difficulty=${difficulty.name}'
      '&camp=${camp.name}'
      '&mode=onePlayer',
    );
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
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    IconButton(
                      onPressed: () => context.go(
                        '/difficulty?game=${gameType.name}',
                      ),
                      tooltip: 'Retour',
                      icon: Icon(Icons.arrow_back, color: colors.textPrimary),
                    ),
                    const SizedBox(height: 16),
                    Text('Choisir votre camp', style: typography.displayLarge),
                    const SizedBox(height: 8),
                    Text(
                      'Le camp 1 commence la partie',
                      style: typography.bodyMedium,
                    ),
                    const SizedBox(height: 40),
                    Row(
                      children: [
                        Expanded(
                          child: _CampOption(
                            label: 'Camp 1',
                            circleColor: colors.piece1,
                            colors: colors,
                            typography: typography,
                            onTap: () =>
                                _onCampSelected(context, Player.player1),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: _CampOption(
                            label: 'Camp 2',
                            circleColor: colors.piece2,
                            colors: colors,
                            typography: typography,
                            onTap: () =>
                                _onCampSelected(context, Player.player2),
                          ),
                        ),
                      ],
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

class _CampOption extends StatelessWidget {
  const _CampOption({
    required this.label,
    required this.circleColor,
    required this.colors,
    required this.typography,
    required this.onTap,
  });

  final String label;
  final Color circleColor;
  final AppColors colors;
  final AppTypography typography;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ThemedCard(
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: circleColor,
                boxShadow: [
                  BoxShadow(
                    color: circleColor.withValues(alpha: 0.45),
                    blurRadius: 18,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              label,
              style: typography.bodyLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
