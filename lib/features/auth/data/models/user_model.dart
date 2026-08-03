import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.displayName,
    super.photoUrl,
    super.createdAt,
  });

  factory UserModel.fromFirebaseUser(
    firebase_auth.User user, {
    String? displayNameOverride,
  }) {
    return UserModel(
      id: user.uid,
      email: user.email ?? '',
      displayName: (displayNameOverride != null && displayNameOverride.isNotEmpty)
          ? displayNameOverride
          : (user.displayName != null && user.displayName!.isNotEmpty
              ? user.displayName!
              : (user.email?.split('@').first ?? 'Joueur')),
      photoUrl: user.photoURL,
      createdAt: user.metadata.creationTime,
    );
  }

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? data['pseudo'] ?? 'Joueur',
      photoUrl: data['photoUrl'],
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] is Timestamp
              ? (data['createdAt'] as Timestamp).toDate()
              : DateTime.tryParse(data['createdAt'].toString()))
          : null,
    );
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? map['pseudo'] ?? 'Joueur',
      photoUrl: map['photoUrl'],
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
