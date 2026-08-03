import 'dart:async';

import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Stream<UserEntity?> get authStateChanges {
    return remoteDataSource.authStateChanges.asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        await localDataSource.clearCachedUser();
        return null;
      }

      // Essayer de récupérer le profil depuis le cache local d'abord
      UserModel? cached = await localDataSource.getCachedUser();
      if (cached != null && cached.id == firebaseUser.uid) {
        return cached;
      }

      UserModel userModel = UserModel.fromFirebaseUser(firebaseUser);
      UserModel? firestoreUser = await remoteDataSource.fetchUserProfile(firebaseUser.uid);
      if (firestoreUser != null) {
        userModel = firestoreUser;
      }

      await localDataSource.cacheUser(userModel);
      return userModel;
    });
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    // Tenter de lire en premier lieu le cache local pour la rapidité hors-ligne
    UserModel? cached = await localDataSource.getCachedUser();
    final firebaseUser = remoteDataSource.currentUser;

    if (cached != null && (firebaseUser == null || cached.id == firebaseUser.uid)) {
      return cached;
    }

    if (firebaseUser != null) {
      UserModel userModel = UserModel.fromFirebaseUser(firebaseUser);
      UserModel? firestoreUser = await remoteDataSource.fetchUserProfile(firebaseUser.uid);
      if (firestoreUser != null) {
        userModel = firestoreUser;
      }

      await localDataSource.cacheUser(userModel);
      return userModel;
    }

    return cached;
  }

  @override
  Future<UserEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final userModel = await remoteDataSource.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await localDataSource.cacheUser(userModel);
    return userModel;
  }

  @override
  Future<UserEntity> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final userModel = await remoteDataSource.signUpWithEmailAndPassword(
      email: email,
      password: password,
      displayName: displayName,
    );
    await localDataSource.cacheUser(userModel);
    return userModel;
  }

  @override
  Future<UserEntity> updateDisplayName(String newDisplayName) async {
    final trimmedName = newDisplayName.trim();
    final currentUser = await getCurrentUser();

    final uid = currentUser?.id ?? remoteDataSource.currentUser?.uid ?? '';
    final email = currentUser?.email ?? remoteDataSource.currentUser?.email ?? '';
    final photoUrl = currentUser?.photoUrl ?? remoteDataSource.currentUser?.photoURL;
    final createdAt = currentUser?.createdAt;

    final updatedModel = UserModel(
      id: uid,
      email: email,
      displayName: trimmedName,
      photoUrl: photoUrl,
      createdAt: createdAt,
    );

    // 1. Sauvegarde IMMÉDIATE et synchrone dans le cache local SharedPreferences !
    await localDataSource.cacheUser(updatedModel);

    // 2. Tentative de mise à jour distante (avec gestion du mode hors ligne)
    try {
      await remoteDataSource.updateDisplayName(trimmedName);
    } catch (_) {
      // Indisponibilité réseau : le cache local est déjà garanti
    }

    return updatedModel;
  }

  @override
  Future<void> signOut() async {
    try {
      await remoteDataSource.signOut();
    } catch (_) {}
    await localDataSource.clearCachedUser();
  }
}
