import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_stats_model.dart';

abstract class ProfileStatsLocalDataSource {
  Future<void> cacheUserStats(UserStatsModel stats);
  Future<UserStatsModel?> getCachedUserStats(String userId);
}

class ProfileStatsLocalDataSourceImpl implements ProfileStatsLocalDataSource {
  final SharedPreferences sharedPreferences;

  ProfileStatsLocalDataSourceImpl({required this.sharedPreferences});

  String _getKey(String userId) => 'CACHED_STATS_$userId';

  @override
  Future<void> cacheUserStats(UserStatsModel stats) async {
    await sharedPreferences.setString(_getKey(stats.userId), stats.toJson());
  }

  @override
  Future<UserStatsModel?> getCachedUserStats(String userId) async {
    final jsonString = sharedPreferences.getString(_getKey(userId));
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        return UserStatsModel.fromJson(jsonString);
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}
