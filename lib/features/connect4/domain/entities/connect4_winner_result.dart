import 'package:equatable/equatable.dart';
import '../../../../shared/enums/player.dart';

class Connect4WinnerResult extends Equatable {
  final Player? winner;
  final List<int>? winningCells;

  const Connect4WinnerResult({this.winner, this.winningCells});

  @override
  List<Object?> get props => [winner, winningCells];
}
