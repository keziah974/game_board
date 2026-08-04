import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/theme/theme_model.dart';
import '../../../../core/theme/logos/themed_logo.dart';
import '../../../../shared/widgets/themed_background.dart';
import '../../../../shared/widgets/themed_button.dart';
import '../../../../shared/widgets/themed_card.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Écran de connexion connecté au backend Firebase Auth (avec support Hors Ligne)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
    if (_formKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      context.read<AuthBloc>().add(
            AuthLoginRequested(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final typography = AppTypography.of(themeType);

        return Scaffold(
          body: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is Authenticated) {
                context.go('/home');
              } else if (state is AuthFailureState) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: colors.accent,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            builder: (context, authState) {
              final isLoading = authState is AuthLoading;

              return ThemedBackground(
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
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // FittedBox : le logo fait 320 px de
                                      // large, on le réduit si la card est
                                      // plus étroite (petits écrans).
                                      const FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: ThemedLogo(),
                                      ),
                                      const SizedBox(height: 32),
                                      TextFormField(
                                        controller: _emailController,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        enabled: !isLoading,
                                        style: typography.bodyLarge,
                                        decoration: const InputDecoration(
                                          labelText: 'Email',
                                          prefixIcon: Icon(Icons.mail_outline),
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return 'Veuillez saisir votre email';
                                          }
                                          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                              .hasMatch(value.trim())) {
                                            return 'Email invalide';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 16),
                                      TextFormField(
                                        controller: _passwordController,
                                        obscureText: true,
                                        enabled: !isLoading,
                                        style: typography.bodyLarge,
                                        decoration: const InputDecoration(
                                          labelText: 'Mot de passe',
                                          prefixIcon: Icon(Icons.lock_outline),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Veuillez saisir votre mot de passe';
                                          }
                                          if (value.length < 6) {
                                            return 'Le mot de passe doit contenir au moins 6 caractères';
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 24),
                                      isLoading
                                          ? Center(
                                              child: CircularProgressIndicator(
                                                color: colors.primary,
                                              ),
                                            )
                                          : ThemedButton.primary(
                                              label: 'Se connecter',
                                              onPressed: _onLoginPressed,
                                            ),
                                      const SizedBox(height: 16),
                                      TextButton(
                                        onPressed: isLoading
                                            ? null
                                            : () => context.go('/register'),
                                        child: Text(
                                          "Pas de compte ? S'inscrire",
                                          style:
                                              typography.bodyMedium.copyWith(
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
                      ),
                      const _ThemeSelector(),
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
