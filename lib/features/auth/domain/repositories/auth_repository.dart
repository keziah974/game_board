import '../entities/user_entity.dart';

abstract class AuthRepository {
  /// Flux des changements d'état d'authentification (fonctionne aussi en hors ligne)
  Stream<UserEntity?> get authStateChanges;

  /// Récupère l'utilisateur actuellement connecté (depuis Firebase ou le cache local)
  Future<UserEntity?> getCurrentUser();

  /// Connexion avec Email et Mot de passe
  Future<UserEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Inscription avec Email, Mot de passe et Pseudo
  Future<UserEntity> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  });

  /// Déconnexion
  Future<void> signOut();
}
