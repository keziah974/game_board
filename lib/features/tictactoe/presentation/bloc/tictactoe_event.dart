import 'package:equatable/equatable.dart';
import '../../../../shared/enums/difficulty.dart';
import '../../../../shared/enums/player.dart';

abstract class TicTacToeEvent extends Equatable {
  const TicTacToeEvent();

  @override
  List<Object?> get props => [];
}

class TicTacToeStarted extends TicTacToeEvent {
  final bool isOnePlayer;
  final Difficulty difficulty;
  final Player humanPlayer;
  final String? userId;

  const TicTacToeStarted({
    required this.isOnePlayer,
    required this.difficulty,
    required this.humanPlayer,
    this.userId,
  });

  @override
  List<Object?> get props => [isOnePlayer, difficulty, humanPlayer, userId];
}

class MovePlayed extends TicTacToeEvent {
  final int index;

  const MovePlayed(this.index);

  @override
  List<Object?> get props => [index];
}

class InternalBotTurnTriggered extends TicTacToeEvent {
  const InternalBotTurnTriggered();
}

class GameReset extends TicTacToeEvent {
  const GameReset();
}
