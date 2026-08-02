import 'package:equatable/equatable.dart';
import '../../../../shared/enums/player.dart';

class CheckersWinnerResult extends Equatable {
  final Player? winner;

  const CheckersWinnerResult({this.winner});

  @override
  List<Object?> get props => [winner];
}
