import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../shared/enums/game_type.dart';
import '../../domain/entities/user_stats_entity.dart';

class UserStatsModel extends UserStatsEntity {
  const UserStatsModel({
    required super.userId,
    super.wins = 0,
    super.losses = 0,
    super.draws = 0,
    super.bestScores = const {},
  });

  factory UserStatsModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawScores = data['bestScores'] as Map<String, dynamic>? ?? {};
    final bestScores = <GameType, String>{};

    rawScores.forEach((key, value) {
      final gameType = GameType.values.firstWhere(
        (e) => e.name == key,
        orElse: () => GameType.ticTacToe,
      );
      bestScores[gameType] = value.toString();
    });

    return UserStatsModel(
      userId: doc.id,
      wins: (data['wins'] as num?)?.toInt() ?? 0,
      losses: (data['losses'] as num?)?.toInt() ?? 0,
      draws: (data['draws'] as num?)?.toInt() ?? 0,
      bestScores: bestScores,
    );
  }

  factory UserStatsModel.fromMap(String userId, Map<String, dynamic> map) {
    final rawScores = map['bestScores'] as Map<String, dynamic>? ?? {};
    final bestScores = <GameType, String>{};

    rawScores.forEach((key, value) {
      final gameType = GameType.values.firstWhere(
        (e) => e.name == key,
        orElse: () => GameType.ticTacToe,
      );
      bestScores[gameType] = value.toString();
    });

    return UserStatsModel(
      userId: userId,
      wins: (map['wins'] as num?)?.toInt() ?? 0,
      losses: (map['losses'] as num?)?.toInt() ?? 0,
      draws: (map['draws'] as num?)?.toInt() ?? 0,
      bestScores: bestScores,
    );
  }

  Map<String, dynamic> toMap() {
    final scoresMap = <String, String>{};
    bestScores.forEach((key, value) {
      scoresMap[key.name] = value;
    });

    return {
      'userId': userId,
      'wins': wins,
      'losses': losses,
      'draws': draws,
      'bestScores': scoresMap,
    };
  }

  String toJson() => json.encode(toMap());

  factory UserStatsModel.fromJson(String source) {
    final decoded = json.decode(source) as Map<String, dynamic>;
    final userId = decoded['userId'] as String? ?? '';
    return UserStatsModel.fromMap(userId, decoded);
  }

  factory UserStatsModel.fromEntity(UserStatsEntity entity) {
    return UserStatsModel(
      userId: entity.userId,
      wins: entity.wins,
      losses: entity.losses,
      draws: entity.draws,
      bestScores: entity.bestScores,
    );
  }
}
