import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_stats_model.dart';

abstract class ProfileStatsRemoteDataSource {
  Stream<UserStatsModel> watchUserStats(String userId);
  Future<UserStatsModel> getUserStats(String userId);
  Future<void> updateUserStats(UserStatsModel stats);
}

class ProfileStatsFirestoreDataSourceImpl implements ProfileStatsRemoteDataSource {
  final FirebaseFirestore firestore;

  ProfileStatsFirestoreDataSourceImpl({FirebaseFirestore? firestore})
      : firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference _getStatsDoc(String userId) {
    return firestore.collection('users').doc(userId).collection('stats').doc('summary');
  }

  @override
  Stream<UserStatsModel> watchUserStats(String userId) {
    return _getStatsDoc(userId).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserStatsModel.fromMap(userId, doc.data() as Map<String, dynamic>);
      }
      return UserStatsModel(userId: userId);
    });
  }

  @override
  Future<UserStatsModel> getUserStats(String userId) async {
    try {
      final doc = await _getStatsDoc(userId).get();
      if (doc.exists && doc.data() != null) {
        return UserStatsModel.fromMap(userId, doc.data() as Map<String, dynamic>);
      }
    } catch (_) {}
    return UserStatsModel(userId: userId);
  }

  @override
  Future<void> updateUserStats(UserStatsModel stats) async {
    await _getStatsDoc(stats.userId).set(stats.toMap(), SetOptions(merge: true));
  }
}
