import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/logos/themed_logo.dart';
import '../../../../shared/widgets/themed_background.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Écran de démarrage : logo animé (fade + scale, easeOutBack) pendant la
/// vérification du statut d'authentification, puis fondu de sortie et
/// redirection vers /home (session active) ou /login.
///
/// Le logo affiché est celui du thème actif ([ThemedLogo]), animé en boucle.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  /// Passe à true après la temporisation : déclenche le fondu de sortie.
  bool _exiting = false;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fade = CurvedAnimation(parent: _entranceController, curve: Curves.easeIn);
    _scale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOutBack),
    );
    _entranceController.forward();

    // Déclencher la vérification de session locale / Firebase
    context.read<AuthBloc>().add(const AuthCheckRequested());

    // Le logo reste affiché 4 s, puis fondu de sortie avant navigation.
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() => _exiting = true);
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
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ThemedBackground(
        child: Center(
          child: AnimatedOpacity(
            opacity: _exiting ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 400),
            onEnd: () {
              if (_exiting && mounted) {
                _checkAndNavigate();
              }
            },
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                // FittedBox : le logo fait 320 px de large, on le réduit
                // sur les écrans plus étroits.
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ThemedLogo(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
