import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../../../core/errors/failures.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Stream<firebase_auth.User?> get authStateChanges;
  firebase_auth.User? get currentUser;
  Future<UserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  });
  Future<UserModel> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  });
  Future<UserModel?> fetchUserProfile(String uid);
  Future<UserModel> updateDisplayName(String newDisplayName);
  Future<void> signOut();
}

class FirebaseAuthDataSourceImpl implements AuthRemoteDataSource {
  final firebase_auth.FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  FirebaseAuthDataSourceImpl({
    firebase_auth.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<firebase_auth.User?> get authStateChanges =>
      firebaseAuth.authStateChanges();

  @override
  firebase_auth.User? get currentUser => firebaseAuth.currentUser;

  @override
  Future<UserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AuthFailure('Impossible de récupérer l\'utilisateur.');
      }

      UserModel? firestoreUser = await fetchUserProfile(firebaseUser.uid);
      if (firestoreUser != null) {
        return firestoreUser;
      }

      return UserModel.fromFirebaseUser(firebaseUser);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthException(e));
    } catch (e) {
      if (e is Failure) rethrow;
      throw AuthFailure(e.toString());
    }
  }

  @override
  Future<UserModel> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AuthFailure('Échec de la création de compte.');
      }

      await firebaseUser.updateDisplayName(displayName.trim());

      final userModel = UserModel.fromFirebaseUser(
        firebaseUser,
        displayNameOverride: displayName.trim(),
      );

      try {
        await firestore.collection('users').doc(firebaseUser.uid).set(
              userModel.toMap(),
              SetOptions(merge: true),
            );
      } catch (_) {
        // En mode hors ligne, la sauvegarde Firestore sera synchronisée ultérieurement
      }

      return userModel;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthException(e));
    } catch (e) {
      if (e is Failure) rethrow;
      throw AuthFailure(e.toString());
    }
  }

  @override
  Future<UserModel?> fetchUserProfile(String uid) async {
    try {
      final doc = await firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromFirestore(doc);
      }
    } catch (_) {
      // Ignorer l'erreur et retourner null si indisponible
    }
    return null;
  }

  @override
  Future<UserModel> updateDisplayName(String newDisplayName) async {
    final firebaseUser = firebaseAuth.currentUser;
    final trimmedName = newDisplayName.trim();

    if (firebaseUser != null) {
      try {
        await firebaseUser.updateDisplayName(trimmedName).timeout(
              const Duration(milliseconds: 1200),
            );
      } catch (_) {
        // Mode hors ligne : expiration courte du réseau Firebase Auth
      }

      try {
        await firestore.collection('users').doc(firebaseUser.uid).set(
          {'displayName': trimmedName},
          SetOptions(merge: true),
        ).timeout(const Duration(milliseconds: 1200));
      } catch (_) {
        // Synchronisation ultérieure par le SDK Firestore
      }

      return UserModel(
        id: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        displayName: trimmedName,
        photoUrl: firebaseUser.photoURL,
        createdAt: firebaseUser.metadata.creationTime,
      );
    }

    throw const AuthFailure('Aucun utilisateur connecté pour modifier le pseudo.');
  }

  @override
  Future<void> signOut() async {
    try {
      await firebaseAuth.signOut();
    } catch (e) {
      throw AuthFailure('Erreur lors de la déconnexion: ${e.toString()}');
    }
  }

  String _mapFirebaseAuthException(firebase_auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Aucun utilisateur trouvé avec cet adresse email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email ou mot de passe incorrect.';
      case 'email-already-in-use':
        return 'Cet email est déjà utilisé par un autre compte.';
      case 'invalid-email':
        return 'Adresse email invalide.';
      case 'weak-password':
        return 'Le mot de passe doit contenir au moins 6 caractères.';
      case 'network-request-failed':
        return 'Connexion réseau indisponible.';
      default:
        return e.message ?? 'Erreur d\'authentification Firebase (${e.code}).';
    }
  }
}
