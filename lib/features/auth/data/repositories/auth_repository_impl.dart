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

      // Essayer de récupérer le profil depuis Firestore ou le cache local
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
    final firebaseUser = remoteDataSource.currentUser;
    if (firebaseUser != null) {
      // Utilisateur présent dans l'instance Firebase Auth (reconnexion automatique / offline)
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
    }

    // Récupération de secours depuis le stockage local hors ligne
    final cachedUser = await localDataSource.getCachedUser();
    return cachedUser;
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
    final userModel = await remoteDataSource.updateDisplayName(newDisplayName);
    await localDataSource.cacheUser(userModel);
    return userModel;
  }

  @override
  Future<void> signOut() async {
    try {
      await remoteDataSource.signOut();
    } catch (_) {}
    await localDataSource.clearCachedUser();
  }
}
