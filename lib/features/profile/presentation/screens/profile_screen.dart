import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/theme/theme_model.dart';
import '../../../../shared/widgets/themed_background.dart';
import '../../../../shared/widgets/themed_button.dart';
import '../../../../shared/widgets/themed_card.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';

/// Écran de profil du joueur.
///
/// Données mock en attendant le branchement AuthBloc/Firestore
/// (voir ai_logs/front_profile.md).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Map<String, String> mockUser = {
    'pseudo': 'Joueur1',
    'avatar': 'J',
  };

  void _onLogout(BuildContext context) {
    context.read<AuthBloc>().add(const AuthLogoutRequested());
    context.go('/login');
  }

  void _onEditProfile(BuildContext context, AppColors colors) {
    // Mock : l'édition du profil (pseudo/avatar) sera branchée par le back.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: colors.surface,
        content: Text(
          'Édition du profil bientôt disponible',
          style: TextStyle(color: colors.textPrimary),
        ),
      ),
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
                      onPressed: () => context.go('/home'),
                      tooltip: 'Retour',
                      icon: Icon(Icons.arrow_back, color: colors.textPrimary),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 56,
                                backgroundColor: colors.primary,
                                child: Text(
                                  mockUser['avatar']!,
                                  style: typography.displayLarge.copyWith(
                                    color: colors.background,
                                    fontSize: 48,
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Material(
                                  color: colors.surface,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: () =>
                                        _onEditProfile(context, colors),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Icon(
                                        Icons.edit,
                                        size: 20,
                                        color: colors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            mockUser['pseudo']!,
                            style: typography.displayMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    GestureDetector(
                      onTap: () => context.go('/stats'),
                      child: ThemedCard(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Icon(Icons.bar_chart, color: colors.primary),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                'Mes statistiques',
                                style: typography.bodyLarge.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: colors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    Center(
                      child: ThemedButton.secondary(
                        label: 'Déconnexion',
                        onPressed: () => _onLogout(context),
                      ),
                    ),
                    const SizedBox(height: 32),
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
