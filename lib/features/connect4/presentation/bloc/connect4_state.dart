import 'package:equatable/equatable.dart';

import '../../../../shared/enums/difficulty.dart';
import '../../../../shared/enums/player.dart';
import '../../domain/entities/connect4_winner_result.dart';

class Connect4State extends Equatable {
  final List<List<Player>> board;
  final Player currentPlayer;
  final Player humanPlayer;
  final bool isOnePlayer;
  final Difficulty difficulty;
  final bool isBotThinking;
  final Connect4WinnerResult gameResult;
  final int scoreP1;
  final int scoreP2;
  final int currentStreak;
  final String? userId;

  const Connect4State({
    required this.board,
    required this.currentPlayer,
    required this.humanPlayer,
    required this.isOnePlayer,
    required this.difficulty,
    required this.isBotThinking,
    required this.gameResult,
    required this.scoreP1,
    required this.scoreP2,
    required this.currentStreak,
    this.userId,
  });

  factory Connect4State.initial() {
    return Connect4State(
      board: List.generate(6, (_) => List.filled(7, Player.none)),
      currentPlayer: Player.player1,
      humanPlayer: Player.player1,
      isOnePlayer: true,
      difficulty: Difficulty.easy,
      isBotThinking: false,
      gameResult: const Connect4WinnerResult(winner: null, winningCells: null),
      scoreP1: 0,
      scoreP2: 0,
      currentStreak: 0,
      userId: null,
    );
  }

  /// Matrice 6x7 d'entiers (0 = vide, 1 = piece1, 2 = piece2) pour Connect4Board
  List<List<int>> get displayGrid {
    final result = List.generate(6, (_) => List<int>.filled(7, 0));
    for (int r = 0; r < 6; r++) {
      for (int c = 0; c < 7; c++) {
        if (board[r][c] == Player.player1) {
          result[r][c] = 1;
        } else if (board[r][c] == Player.player2) {
          result[r][c] = 2;
        }
      }
    }
    return result;
  }

  bool get isGameOver => gameResult.winner != null;

  Connect4State copyWith({
    List<List<Player>>? board,
    Player? currentPlayer,
    Player? humanPlayer,
    bool? isOnePlayer,
    Difficulty? difficulty,
    bool? isBotThinking,
    Connect4WinnerResult? gameResult,
    int? scoreP1,
    int? scoreP2,
    int? currentStreak,
    String? userId,
  }) {
    return Connect4State(
      board: board ?? this.board,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      humanPlayer: humanPlayer ?? this.humanPlayer,
      isOnePlayer: isOnePlayer ?? this.isOnePlayer,
      difficulty: difficulty ?? this.difficulty,
      isBotThinking: isBotThinking ?? this.isBotThinking,
      gameResult: gameResult ?? this.gameResult,
      scoreP1: scoreP1 ?? this.scoreP1,
      scoreP2: scoreP2 ?? this.scoreP2,
      currentStreak: currentStreak ?? this.currentStreak,
      userId: userId ?? this.userId,
    );
  }

  @override
  List<Object?> get props => [
        board,
        currentPlayer,
        humanPlayer,
        isOnePlayer,
        difficulty,
        isBotThinking,
        gameResult,
        scoreP1,
        scoreP2,
        currentStreak,
        userId,
      ];
}
