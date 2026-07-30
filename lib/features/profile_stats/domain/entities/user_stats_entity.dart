import 'package:equatable/equatable.dart';

import '../../../../shared/enums/game_type.dart';

class UserStatsEntity extends Equatable {
  final String userId;
  final int wins;
  final int losses;
  final int draws;
  final Map<GameType, String> bestScores;

  const UserStatsEntity({
    required this.userId,
    this.wins = 0,
    this.losses = 0,
    this.draws = 0,
    this.bestScores = const {},
  });

  UserStatsEntity copyWith({
    String? userId,
    int? wins,
    int? losses,
    int? draws,
    Map<GameType, String>? bestScores,
  }) {
    return UserStatsEntity(
      userId: userId ?? this.userId,
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      draws: draws ?? this.draws,
      bestScores: bestScores ?? this.bestScores,
    );
  }

  @override
  List<Object?> get props => [userId, wins, losses, draws, bestScores];
}
