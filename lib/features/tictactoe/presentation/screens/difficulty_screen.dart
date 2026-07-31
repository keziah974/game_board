import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/theme/theme_model.dart';
import '../../../../shared/enums/difficulty.dart';
import '../../../../shared/enums/game_type.dart';
import '../../../../shared/widgets/themed_background.dart';
import '../../../../shared/widgets/themed_button.dart';
import '../../../../shared/widgets/themed_card.dart';

/// Écran de sélection de la difficulté (mode 1 joueur).
///
/// Attend le paramètre de requête `game` sur /difficulty.
class DifficultyScreen extends StatefulWidget {
  const DifficultyScreen({super.key, required this.gameType});

  final GameType gameType;

  @override
  State<DifficultyScreen> createState() => _DifficultyScreenState();
}

class _DifficultyScreenState extends State<DifficultyScreen> {
  static const Map<Difficulty, String> _names = {
    Difficulty.easy: 'Facile',
    Difficulty.medium: 'Moyen',
    Difficulty.hard: 'Difficile',
  };

  static const Map<Difficulty, String> _descriptions = {
    Difficulty.easy: 'Pour débuter',
    Difficulty.medium: 'Un vrai défi',
    Difficulty.hard: 'Bonne chance...',
  };

  Difficulty? _selected;

  void _onContinue() {
    final difficulty = _selected;
    if (difficulty == null) return;
    context.go(
      '/camp?game=${widget.gameType.name}&difficulty=${difficulty.name}',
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
                        '/game-select?game=${widget.gameType.name}',
                      ),
                      tooltip: 'Retour',
                      icon: Icon(Icons.arrow_back, color: colors.textPrimary),
                    ),
                    const SizedBox(height: 16),
                    Text('Difficulté', style: typography.displayLarge),
                    const SizedBox(height: 8),
                    Text(
                      'Choisis le niveau de l\'ordinateur',
                      style: typography.bodyMedium,
                    ),
                    const SizedBox(height: 32),
                    Expanded(
                      child: Column(
                        children: [
                          for (final difficulty in Difficulty.values) ...[
                            _DifficultyCard(
                              name: _names[difficulty]!,
                              description: _descriptions[difficulty]!,
                              selected: _selected == difficulty,
                              colors: colors,
                              typography: typography,
                              onTap: () =>
                                  setState(() => _selected = difficulty),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: ThemedButton.primary(
                        label: 'Continuer',
                        onPressed: _selected == null ? null : _onContinue,
                      ),
                    ),
                    const SizedBox(height: 24),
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

/// Card de difficulté : bordure primary + zoom 1.05 quand sélectionnée.
class _DifficultyCard extends StatelessWidget {
  const _DifficultyCard({
    required this.name,
    required this.description,
    required this.selected,
    required this.colors,
    required this.typography,
    required this.onTap,
  });

  final String name;
  final String description;
  final bool selected;
  final AppColors colors;
  final AppTypography typography;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? colors.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: ThemedCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: typography.bodyLarge.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(description, style: typography.bodyMedium),
                    ],
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle, color: colors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
