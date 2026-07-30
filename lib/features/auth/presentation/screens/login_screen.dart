import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/theme/theme_model.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/themed_background.dart';
import '../../../../shared/widgets/themed_button.dart';
import '../../../../shared/widgets/themed_card.dart';

/// Écran de connexion (MOCK) : simule une authentification d'une seconde
/// puis redirige vers /home. Permet aussi de changer de thème.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_loading) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) context.go('/home');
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
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: ThemedCard(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const AppLogo(fontSize: 30),
                                const SizedBox(height: 32),
                                TextField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  style: typography.bodyLarge,
                                  decoration: const InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: Icon(Icons.mail_outline),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextField(
                                  controller: _passwordController,
                                  obscureText: true,
                                  style: typography.bodyLarge,
                                  decoration: const InputDecoration(
                                    labelText: 'Mot de passe',
                                    prefixIcon: Icon(Icons.lock_outline),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                _loading
                                    ? Center(
                                        child: CircularProgressIndicator(
                                          color: colors.primary,
                                        ),
                                      )
                                    : ThemedButton.primary(
                                        label: 'Se connecter',
                                        onPressed: _login,
                                      ),
                                const SizedBox(height: 16),
                                TextButton(
                                  onPressed: () => context.go('/register'),
                                  child: Text(
                                    "Pas de compte ? S'inscrire",
                                    style: typography.bodyMedium.copyWith(
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const _ThemeSelector(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Sélecteur de thème : trois boutons texte Cyber / Ember / Nova.
class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, current) {
        final colors = AppColors.of(current);
        final typography = AppTypography.of(current);

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final type in AppThemeType.values)
                TextButton(
                  onPressed: () =>
                      context.read<ThemeCubit>().switchTheme(type),
                  child: Text(
                    switch (type) {
                      AppThemeType.cyber => 'Cyber',
                      AppThemeType.ember => 'Ember',
                      AppThemeType.nova => 'Nova',
                    },
                    style: typography.labelLarge.copyWith(
                      color: type == current
                          ? colors.primary
                          : colors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
