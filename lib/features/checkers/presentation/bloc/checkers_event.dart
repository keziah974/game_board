import 'package:equatable/equatable.dart';
import '../../../../shared/enums/difficulty.dart';
import '../../../../shared/enums/player.dart';

abstract class CheckersEvent extends Equatable {
  const CheckersEvent();

  @override
  List<Object?> get props => [];
}

class CheckersStarted extends CheckersEvent {
  final bool isOnePlayer;
  final Difficulty difficulty;
  final Player humanPlayer;
  final String? userId;
  final int boardSize;

  const CheckersStarted({
    required this.isOnePlayer,
    required this.difficulty,
    required this.humanPlayer,
    this.userId,
    this.boardSize = 10,
  });

  @override
  List<Object?> get props => [isOnePlayer, difficulty, humanPlayer, userId, boardSize];
}

class CheckersPieceSelected extends CheckersEvent {
  final String cell;

  const CheckersPieceSelected(this.cell);

  @override
  List<Object?> get props => [cell];
}

class CheckersMovePlayed extends CheckersEvent {
  final String toCell;

  const CheckersMovePlayed(this.toCell);

  @override
  List<Object?> get props => [toCell];
}

class InternalCheckersBotTurnTriggered extends CheckersEvent {
  const InternalCheckersBotTurnTriggered();
}

class CheckersReset extends CheckersEvent {
  const CheckersReset();
}
