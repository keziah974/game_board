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
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../profile_stats/domain/entities/user_stats_entity.dart';
import '../../../profile_stats/presentation/cubit/profile_stats_cubit.dart';
import '../../../profile_stats/presentation/cubit/profile_stats_state.dart';

/// Écran d'accueil : profil du joueur, stats réelles Firestore et accès aux jeux.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Map<GameType, String> _gameNames = {
    GameType.ticTacToe: 'Morpion',
    GameType.connect4: 'Puissance 4',
    GameType.checkers: 'Dames',
  };

  static const Map<GameType, IconData> _gameIcons = {
    GameType.ticTacToe: Icons.grid_3x3,
    GameType.connect4: Icons.blur_circular,
    GameType.checkers: Icons.apps,
  };

  static const Map<GameType, String> _defaultRecords = {
    GameType.ticTacToe: 'Aucun record',
    GameType.connect4: 'Aucun record',
    GameType.checkers: 'Aucun record',
  };

  @override
  void initState() {
    super.initState();
    _fetchStatsForCurrentUser();
  }

  void _fetchStatsForCurrentUser() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<ProfileStatsCubit>().loadStats(authState.user.id);
    }
  }

  void _onLogout(BuildContext context) {
    context.read<AuthBloc>().add(const AuthLogoutRequested());
    context.go('/login');
  }

  void _openThemePicker(BuildContext context) {
    final themeCubit = context.read<ThemeCubit>();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: themeCubit,
        child: const _ThemePickerSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, authState) {
        if (authState is Authenticated) {
          context.read<ProfileStatsCubit>().loadStats(authState.user.id);
        }
      },
      child: BlocBuilder<ThemeCubit, AppThemeType>(
        builder: (context, themeType) {
          final colors = AppColors.of(themeType);
          final typography = AppTypography.of(themeType);

          return Scaffold(
            body: ThemedBackground(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, authState) {
                      final currentUser =
                          authState is Authenticated ? authState.user : null;

                      return BlocBuilder<ProfileStatsCubit, ProfileStatsState>(
                        builder: (context, statsState) {
                          final UserStatsEntity stats =
                              statsState is ProfileStatsLoaded
                                  ? statsState.stats
                                  : UserStatsEntity(
                                      userId: currentUser?.id ?? '',
                                    );

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 16),
                              _Header(
                                user: currentUser,
                                colors: colors,
                                typography: typography,
                                onThemeTap: () => _openThemePicker(context),
                                onLogoutTap: () => _onLogout(context),
                              ),
                              const SizedBox(height: 24),
                              _StatsRow(
                                stats: stats,
                                colors: colors,
                                typography: typography,
                              ),
                              const SizedBox(height: 32),
                              Text('Jeux', style: typography.displayMedium),
                              const SizedBox(height: 16),
                              Expanded(
                                child: ListView.separated(
                                  itemCount: _gameNames.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 16),
                                  itemBuilder: (context, index) {
                                    final gameType =
                                        _gameNames.keys.elementAt(index);
                                    final bestScore = stats.bestScores[gameType] ??
                                        _defaultRecords[gameType]!;

                                    return _GameCard(
                                      gameType: gameType,
                                      name: _gameNames[gameType]!,
                                      icon: _gameIcons[gameType]!,
                                      bestScore: bestScore,
                                      colors: colors,
                                      typography: typography,
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Avatar + pseudo dynamique à gauche, boutons thème et déconnexion à droite.
class _Header extends StatelessWidget {
  const _Header({
    required this.user,
    required this.colors,
    required this.typography,
    required this.onThemeTap,
    required this.onLogoutTap,
  });

  final UserEntity? user;
  final AppColors colors;
  final AppTypography typography;
  final VoidCallback onThemeTap;
  final VoidCallback onLogoutTap;

  @override
  Widget build(BuildContext context) {
    final pseudo = (user?.displayName != null && user!.displayName.isNotEmpty)
        ? user!.displayName
        : 'Joueur';
    final avatarInitial = pseudo.isNotEmpty ? pseudo[0].toUpperCase() : 'J';

    return Row(
      children: [
        GestureDetector(
          onTap: () => context.go('/profile'),
          child: CircleAvatar(
            radius: 24,
            backgroundColor: colors.primary,
            child: Text(
              avatarInitial,
              style:
                  typography.displayMedium.copyWith(color: colors.background),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bienvenue,', style: typography.bodyMedium),
              Text(
                pseudo,
                style: typography.bodyLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onThemeTap,
          tooltip: 'Changer de thème',
          icon: Icon(Icons.palette_outlined, color: colors.primary),
        ),
        IconButton(
          onPressed: onLogoutTap,
          tooltip: 'Déconnexion',
          icon: Icon(Icons.logout, color: colors.textSecondary),
        ),
      ],
    );
  }
}

/// Victoires / défaites / nuls dynamiques sous forme de chips.
class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.stats,
    required this.colors,
    required this.typography,
  });

  final UserStatsEntity stats;
  final AppColors colors;
  final AppTypography typography;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatChip(
          label: 'Victoires',
          value: stats.wins,
          color: colors.winHighlight,
          typography: typography,
          surface: colors.surface,
        ),
        const SizedBox(width: 12),
        _StatChip(
          label: 'Défaites',
          value: stats.losses,
          color: colors.accent,
          typography: typography,
          surface: colors.surface,
        ),
        const SizedBox(width: 12),
        _StatChip(
          label: 'Nuls',
          value: stats.draws,
          color: colors.textSecondary,
          typography: typography,
          surface: colors.surface,
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
    required this.typography,
    required this.surface,
  });

  final String label;
  final int value;
  final Color color;
  final AppTypography typography;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: surface.withValues(alpha: 0.6),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: typography.displayMedium.copyWith(color: color),
            ),
            const SizedBox(height: 2),
            Text(label, style: typography.bodyMedium),
          ],
        ),
      ),
    );
  }
}

/// Carte d'un jeu : icône, nom, meilleur score réel/mémorisé. Tap → /game-select.
class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.gameType,
    required this.name,
    required this.icon,
    required this.bestScore,
    required this.colors,
    required this.typography,
  });

  final GameType gameType;
  final String name;
  final IconData icon;
  final String bestScore;
  final AppColors colors;
  final AppTypography typography;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/game-select?game=${gameType.name}'),
      child: ThemedCard(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: colors.primary.withValues(alpha: 0.15),
              ),
              child: Icon(icon, color: colors.primary, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: typography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  )),
                  const SizedBox(height: 4),
                  Text(
                    'Record : $bestScore',
                    style: typography.bodyMedium,
                  ),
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

/// Bottom sheet de sélection du thème (Cyber / Ember / Nova).
class _ThemePickerSheet extends StatelessWidget {
  const _ThemePickerSheet();

  static const Map<AppThemeType, String> _themeNames = {
    AppThemeType.cyber: 'Cyber',
    AppThemeType.ember: 'Ember',
    AppThemeType.nova: 'Nova',
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, current) {
        final colors = AppColors.of(current);
        final typography = AppTypography.of(current);

        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: colors.surface,
            border: Border.all(color: colors.primary.withValues(alpha: 0.4)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Choisir un thème', style: typography.displayMedium),
              const SizedBox(height: 16),
              for (final type in AppThemeType.values) ...[
                _ThemeOption(
                  type: type,
                  name: _themeNames[type]!,
                  selected: type == current,
                  typography: typography,
                  currentColors: colors,
                ),
                if (type != AppThemeType.values.last)
                  const SizedBox(height: 8),
              ],
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.type,
    required this.name,
    required this.selected,
    required this.typography,
    required this.currentColors,
  });

  final AppThemeType type;
  final String name;
  final bool selected;
  final AppTypography typography;
  final AppColors currentColors;

  @override
  Widget build(BuildContext context) {
    final optionColors = AppColors.of(type);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        context.read<ThemeCubit>().switchTheme(type);
        Navigator.of(context).pop();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? currentColors.primary
                : currentColors.textSecondary.withValues(alpha: 0.3),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [optionColors.primary, optionColors.secondary],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(name, style: typography.bodyLarge)),
            if (selected)
              Icon(Icons.check_circle, color: currentColors.primary),
          ],
        ),
      ),
    );
  }
}
