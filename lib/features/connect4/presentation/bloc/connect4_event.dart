import 'package:equatable/equatable.dart';
import '../../../../shared/enums/difficulty.dart';
import '../../../../shared/enums/player.dart';

abstract class Connect4Event extends Equatable {
  const Connect4Event();

  @override
  List<Object?> get props => [];
}

class Connect4Started extends Connect4Event {
  final bool isOnePlayer;
  final Difficulty difficulty;
  final Player humanPlayer;
  final String? userId;

  const Connect4Started({
    required this.isOnePlayer,
    required this.difficulty,
    required this.humanPlayer,
    this.userId,
  });

  @override
  List<Object?> get props => [isOnePlayer, difficulty, humanPlayer, userId];
}

class Connect4ColumnTapped extends Connect4Event {
  final int column;

  const Connect4ColumnTapped(this.column);

  @override
  List<Object?> get props => [column];
}

class InternalConnect4BotTurnTriggered extends Connect4Event {
  const InternalConnect4BotTurnTriggered();
}

class Connect4Reset extends Connect4Event {
  const Connect4Reset();
}
