import '../../../../core/usecases/usecase.dart';
import '../entities/user_stats_entity.dart';
import '../repositories/profile_stats_repository.dart';

class GetUserStatsUseCase implements UseCase<UserStatsEntity, String> {
  final ProfileStatsRepository repository;

  GetUserStatsUseCase(this.repository);

  @override
  Future<UserStatsEntity> call(String userId) async {
    return await repository.getUserStats(userId);
  }
}
