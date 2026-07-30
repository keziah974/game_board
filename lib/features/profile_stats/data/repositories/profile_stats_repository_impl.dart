import '../../domain/entities/user_stats_entity.dart';
import '../../domain/repositories/profile_stats_repository.dart';
import '../datasources/profile_stats_local_data_source.dart';
import '../datasources/profile_stats_remote_data_source.dart';
import '../models/user_stats_model.dart';

class ProfileStatsRepositoryImpl implements ProfileStatsRepository {
  final ProfileStatsRemoteDataSource remoteDataSource;
  final ProfileStatsLocalDataSource localDataSource;

  ProfileStatsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Stream<UserStatsEntity> watchUserStats(String userId) {
    return remoteDataSource.watchUserStats(userId).map((model) {
      localDataSource.cacheUserStats(model);
      return model;
    });
  }

  @override
  Future<UserStatsEntity> getUserStats(String userId) async {
    // Tenter de récupérer les données distantes (ou le cache Firestore s'il est hors ligne)
    try {
      final remoteModel = await remoteDataSource.getUserStats(userId);
      await localDataSource.cacheUserStats(remoteModel);
      return remoteModel;
    } catch (_) {
      final cached = await localDataSource.getCachedUserStats(userId);
      return cached ?? UserStatsEntity(userId: userId);
    }
  }

  @override
  Future<void> updateUserStats(UserStatsEntity stats) async {
    final model = UserStatsModel.fromEntity(stats);
    await localDataSource.cacheUserStats(model);
    await remoteDataSource.updateUserStats(model);
  }
}
