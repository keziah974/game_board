import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/themed_background.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Écran de démarrage : logo animé (fade + scale) pendant la vérification du statut d'authentification
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();

    // Déclencher la vérification de session locale / Firebase
    context.read<AuthBloc>().add(const AuthCheckRequested());

    // Après temporisation d'au moins 1.5s pour la fluidité visuelle
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        _checkAndNavigate();
      }
    });
  }

  void _checkAndNavigate() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.go('/home');
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Redirection réactive si l'état change pendant le splash
        if (_controller.isCompleted) {
          _checkAndNavigate();
        }
      },
      child: Scaffold(
        body: ThemedBackground(
          child: Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: const AppLogo(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
