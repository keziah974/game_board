import 'package:equatable/equatable.dart';
import '../../../../shared/enums/player.dart';

class WinnerResult extends Equatable {
  final Player? winner;
  final List<int>? winningLine;

  const WinnerResult({this.winner, this.winningLine});

  @override
  List<Object?> get props => [winner, winningLine];
}
