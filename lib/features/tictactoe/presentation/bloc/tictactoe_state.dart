import 'package:equatable/equatable.dart';

import '../../../../shared/enums/difficulty.dart';
import '../../../../shared/enums/player.dart';
import '../../domain/entities/winner_result.dart';

class TicTacToeState extends Equatable {
  final List<Player> board;
  final Player currentPlayer;
  final Player humanPlayer;
  final bool isOnePlayer;
  final Difficulty difficulty;
  final bool isBotThinking;
  final WinnerResult gameResult;
  final int scoreP1;
  final int scoreP2;
  final int currentStreak;
  final String? userId;

  const TicTacToeState({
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

  factory TicTacToeState.initial() {
    return const TicTacToeState(
      board: [
        Player.none, Player.none, Player.none,
        Player.none, Player.none, Player.none,
        Player.none, Player.none, Player.none,
      ],
      currentPlayer: Player.player1,
      humanPlayer: Player.player1,
      isOnePlayer: true,
      difficulty: Difficulty.easy,
      isBotThinking: false,
      gameResult: WinnerResult(winner: null, winningLine: null),
      scoreP1: 0,
      scoreP2: 0,
      currentStreak: 0,
      userId: null,
    );
  }

  /// Helper pour alimenter TicTacToeBoard (matrice 3x3 'X', 'O' ou null)
  List<List<String?>> get grid {
    final result = List.generate(3, (_) => List<String?>.filled(3, null));
    for (int i = 0; i < 9; i++) {
      final row = i ~/ 3;
      final col = i % 3;
      final cell = board[i];
      if (cell == Player.player1) {
        result[row][col] = 'X';
      } else if (cell == Player.player2) {
        result[row][col] = 'O';
      }
    }
    return result;
  }

  bool get isGameOver => gameResult.winner != null;

  TicTacToeState copyWith({
    List<Player>? board,
    Player? currentPlayer,
    Player? humanPlayer,
    bool? isOnePlayer,
    Difficulty? difficulty,
    bool? isBotThinking,
    WinnerResult? gameResult,
    int? scoreP1,
    int? scoreP2,
    int? currentStreak,
    String? userId,
  }) {
    return TicTacToeState(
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
