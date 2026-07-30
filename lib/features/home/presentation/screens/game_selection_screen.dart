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

/// Écran de choix du mode de jeu (1 ou 2 joueurs) pour le jeu sélectionné.
///
/// Attend le paramètre de requête `game` (GameType.name) depuis /game-select.
class GameSelectionScreen extends StatefulWidget {
  const GameSelectionScreen({super.key, required this.gameType});

  final GameType gameType;

  static const Map<GameType, String> gameNames = {
    GameType.ticTacToe: 'Morpion',
    GameType.connect4: 'Puissance 4',
    GameType.checkers: 'Dames',
  };

  @override
  State<GameSelectionScreen> createState() => _GameSelectionScreenState();
}

class _GameSelectionScreenState extends State<GameSelectionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final typography = AppTypography.of(themeType);
        final gameName =
            GameSelectionScreen.gameNames[widget.gameType] ?? 'Jeu';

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
                      onPressed: () => context.go('/home'),
                      tooltip: 'Retour',
                      icon: Icon(Icons.arrow_back, color: colors.textPrimary),
                    ),
                    const SizedBox(height: 16),
                    Text(gameName, style: typography.displayLarge),
                    const SizedBox(height: 8),
                    Text('Choisis ton mode de jeu',
                        style: typography.bodyMedium),
                    const SizedBox(height: 40),
                    Expanded(
                      child: SlideTransition(
                        position: _slide,
                        child: FadeTransition(
                          opacity: _fade,
                          child: Column(
                            children: [
                              _ModeCard(
                                icon: Icons.person,
                                title: '1 Joueur',
                                subtitle: 'Affronte l\'ordinateur',
                                colors: colors,
                                typography: typography,
                                onTap: () => context.go(
                                  '/difficulty?game=${widget.gameType.name}',
                                ),
                              ),
                              const SizedBox(height: 20),
                              _ModeCard(
                                icon: Icons.people,
                                title: '2 Joueurs',
                                subtitle: 'Affronte un ami sur cet appareil',
                                colors: colors,
                                typography: typography,
                                onTap: () => context.go(
                                  '/game?game=${widget.gameType.name}'
                                  '&mode=twoPlayers',
                                ),
                              ),
                            ],
                          ),
                        ),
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

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.typography,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final AppColors colors;
  final AppTypography typography;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ThemedCard(
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [colors.primary, colors.secondary],
                ),
              ),
              child: Icon(icon, color: colors.background, size: 30),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: typography.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: typography.bodyMedium),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: colors.textSecondary),
          ],
        ),
      ),
    );
  }
}
