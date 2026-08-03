import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/themed_background.dart';
import '../../shared/widgets/themed_button.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/theme_cubit.dart';
import '../theme/theme_model.dart';

/// Écran affiché par GoRouter pour toute route inconnue.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final typography = AppTypography.of(themeType);

        return Scaffold(
          body: ThemedBackground(
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.explore_off,
                        size: 64,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Page introuvable',
                        style: typography.displayMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'La page demandée n\'existe pas ou plus.',
                        style: typography.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      ThemedButton.primary(
                        label: 'Retour',
                        onPressed: () => context.go('/home'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
