import '../entities/user_stats_entity.dart';

abstract class ProfileStatsRepository {
  Stream<UserStatsEntity> watchUserStats(String userId);
  Future<UserStatsEntity> getUserStats(String userId);
  Future<void> updateUserStats(UserStatsEntity stats);
}
