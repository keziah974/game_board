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
import '../../../auth/presentation/bloc/auth_state.dart';

/// Écran de profil du joueur raccordé à AuthBloc.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _onLogout(BuildContext context) {
    context.read<AuthBloc>().add(const AuthLogoutRequested());
    context.go('/login');
  }

  void _onEditProfile(
    BuildContext context,
    AppColors colors,
    AppTypography typography,
    String currentName,
  ) {
    final controller = TextEditingController(text: currentName);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.primary.withValues(alpha: 0.4)),
        ),
        title: Text('Modifier le pseudo', style: typography.displayMedium),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: typography.bodyLarge.copyWith(color: colors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Nouveau pseudo',
            hintStyle: typography.bodyMedium.copyWith(color: colors.textSecondary),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colors.primary.withValues(alpha: 0.5)),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: colors.primary, width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'Annuler',
              style: typography.bodyMedium.copyWith(color: colors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                context.read<AuthBloc>().add(
                      AuthUpdateDisplayNameRequested(newName),
                    );
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: colors.surface,
                    content: Text(
                      'Pseudo mis à jour !',
                      style: TextStyle(color: colors.textPrimary),
                    ),
                  ),
                );
              }
            },
            child: Text(
              'Enregistrer',
              style: typography.bodyMedium.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final typography = AppTypography.of(themeType);

        return BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            final user = authState is Authenticated ? authState.user : null;
            final pseudo = (user?.displayName != null && user!.displayName.isNotEmpty)
                ? user.displayName
                : 'Joueur';
            final avatarInitial = pseudo.isNotEmpty ? pseudo[0].toUpperCase() : 'J';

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
                                      avatarInitial,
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
                                        onTap: () => _onEditProfile(
                                          context,
                                          colors,
                                          typography,
                                          pseudo,
                                        ),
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
                                pseudo,
                                style: typography.displayMedium,
                              ),
                              if (user?.email != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  user!.email,
                                  style: typography.bodyMedium.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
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
      },
    );
  }
}
