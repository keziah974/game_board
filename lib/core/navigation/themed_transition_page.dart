import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../theme/theme_cubit.dart';
import '../theme/theme_model.dart';

/// Page de route GoRouter dont la transition dépend du thème actif :
/// - Cyber : fade + zoom léger
/// - Ember : glissement depuis la droite
/// - Nova  : fade + légère rotation
CustomTransitionPage<void> themedTransitionPage({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  final themeType = context.read<ThemeCubit>().state;

  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      switch (themeType) {
        case AppThemeType.cyber:
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                ),
              ),
              child: child,
            ),
          );
        case AppThemeType.ember:
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          );
        case AppThemeType.nova:
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
            child: RotationTransition(
              turns: Tween<double>(begin: 0.015, end: 0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOut),
              ),
              child: child,
            ),
          );
      }
    },
  );
}
