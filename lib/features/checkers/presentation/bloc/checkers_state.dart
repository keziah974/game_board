import 'package:equatable/equatable.dart';

import '../../../../shared/enums/difficulty.dart';
import '../../../../shared/enums/player.dart';
import '../../domain/entities/checkers_winner_result.dart';

class CheckersState extends Equatable {
  final Map<String, String> pieces;
  final String? selectedCell;
  final List<String> validMoves;
  final List<String> mandatoryCaptures;
  final String? activeSequenceCell;
  final Player currentPlayer;
  final Player humanPlayer;
  final bool isOnePlayer;
  final Difficulty difficulty;
  final bool isBotThinking;
  final CheckersWinnerResult gameResult;
  final int scoreP1;
  final int scoreP2;
  final int currentStreak;
  final int boardSize;
  final String? userId;

  const CheckersState({
    required this.pieces,
    required this.selectedCell,
    required this.validMoves,
    required this.mandatoryCaptures,
    required this.activeSequenceCell,
    required this.currentPlayer,
    required this.humanPlayer,
    required this.isOnePlayer,
    required this.difficulty,
    required this.isBotThinking,
    required this.gameResult,
    required this.scoreP1,
    required this.scoreP2,
    required this.currentStreak,
    required this.boardSize,
    this.userId,
  });

  factory CheckersState.initial({int boardSize = 10}) {
    return CheckersState(
      pieces: const {},
      selectedCell: null,
      validMoves: const [],
      mandatoryCaptures: const [],
      activeSequenceCell: null,
      currentPlayer: Player.player1,
      humanPlayer: Player.player1,
      isOnePlayer: true,
      difficulty: Difficulty.easy,
      isBotThinking: false,
      gameResult: const CheckersWinnerResult(winner: null),
      scoreP1: 0,
      scoreP2: 0,
      currentStreak: 0,
      boardSize: boardSize,
      userId: null,
    );
  }

  bool get isGameOver => gameResult.winner != null;

  CheckersState copyWith({
    Map<String, String>? pieces,
    String? Function()? selectedCell,
    List<String>? validMoves,
    List<String>? mandatoryCaptures,
    String? Function()? activeSequenceCell,
    Player? currentPlayer,
    Player? humanPlayer,
    bool? isOnePlayer,
    Difficulty? difficulty,
    bool? isBotThinking,
    CheckersWinnerResult? gameResult,
    int? scoreP1,
    int? scoreP2,
    int? currentStreak,
    int? boardSize,
    String? userId,
  }) {
    return CheckersState(
      pieces: pieces ?? this.pieces,
      selectedCell: selectedCell != null ? selectedCell() : this.selectedCell,
      validMoves: validMoves ?? this.validMoves,
      mandatoryCaptures: mandatoryCaptures ?? this.mandatoryCaptures,
      activeSequenceCell:
          activeSequenceCell != null ? activeSequenceCell() : this.activeSequenceCell,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      humanPlayer: humanPlayer ?? this.humanPlayer,
      isOnePlayer: isOnePlayer ?? this.isOnePlayer,
      difficulty: difficulty ?? this.difficulty,
      isBotThinking: isBotThinking ?? this.isBotThinking,
      gameResult: gameResult ?? this.gameResult,
      scoreP1: scoreP1 ?? this.scoreP1,
      scoreP2: scoreP2 ?? this.scoreP2,
      currentStreak: currentStreak ?? this.currentStreak,
      boardSize: boardSize ?? this.boardSize,
      userId: userId ?? this.userId,
    );
  }

  @override
  List<Object?> get props => [
        pieces,
        selectedCell,
        validMoves,
        mandatoryCaptures,
        activeSequenceCell,
        currentPlayer,
        humanPlayer,
        isOnePlayer,
        difficulty,
        isBotThinking,
        gameResult,
        scoreP1,
        scoreP2,
        currentStreak,
        boardSize,
        userId,
      ];
}
