import 'dart:math';
import '../../../../shared/enums/difficulty.dart';
import '../../../../shared/enums/player.dart';
import '../../domain/entities/winner_result.dart';
import '../../domain/repositories/game_engine.dart';

class TicTacToeEngine implements GameEngine {
  static const List<List<int>> _winningLines = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], // Lignes horizontales
    [0, 3, 6], [1, 4, 7], [2, 5, 8], // Lignes verticales
    [0, 4, 8], [2, 4, 6],           // Diagonales
  ];

  final Random _random = Random();

  @override
  List<int> getValidMoves(List<Player> board) {
    final validMoves = <int>[];
    for (int i = 0; i < board.length; i++) {
      if (board[i] == Player.none) {
        validMoves.add(i);
      }
    }
    return validMoves;
  }

  @override
  List<Player> applyMove(List<Player> board, int index, Player player) {
    final newBoard = List<Player>.from(board);
    newBoard[index] = player;
    return newBoard;
  }

  @override
  WinnerResult getWinner(List<Player> board) {
    for (final line in _winningLines) {
      final p1 = board[line[0]];
      final p2 = board[line[1]];
      final p3 = board[line[2]];

      if (p1 != Player.none && p1 == p2 && p2 == p3) {
        return WinnerResult(winner: p1, winningLine: line);
      }
    }

    if (!board.contains(Player.none)) {
      return const WinnerResult(winner: Player.none, winningLine: null);
    }

    return const WinnerResult(winner: null, winningLine: null);
  }

  @override
  int getBestMove(List<Player> board, Player botPlayer, Difficulty difficulty) {
    final validMoves = getValidMoves(board);
    if (validMoves.isEmpty) return -1;

    switch (difficulty) {
      case Difficulty.easy:
        return _getRandomMove(validMoves);
      case Difficulty.medium:
        return _getMediumMove(board, botPlayer, validMoves);
      case Difficulty.hard:
        return _getMinimaxMove(board, botPlayer);
    }
  }

  int _getRandomMove(List<int> validMoves) {
    return validMoves[_random.nextInt(validMoves.length)];
  }

  int _getMediumMove(List<Player> board, Player botPlayer, List<int> validMoves) {
    final opponent = botPlayer == Player.player1 ? Player.player2 : Player.player1;

    // 1. Coup gagnant pour le bot s'il existe
    for (final move in validMoves) {
      final testBoard = applyMove(board, move, botPlayer);
      if (getWinner(testBoard).winner == botPlayer) {
        return move;
      }
    }

    // 2. Bloquer un coup gagnant adverse s'il existe
    for (final move in validMoves) {
      final testBoard = applyMove(board, move, opponent);
      if (getWinner(testBoard).winner == opponent) {
        return move;
      }
    }

    // 3. Jouer le centre si disponible
    if (validMoves.contains(4)) {
      return 4;
    }

    // 4. Sinon coup aléatoire
    return _getRandomMove(validMoves);
  }

  int _getMinimaxMove(List<Player> board, Player botPlayer) {
    int bestScore = -1000;
    int bestMove = -1;
    final opponent = botPlayer == Player.player1 ? Player.player2 : Player.player1;

    for (final move in getValidMoves(board)) {
      final tempBoard = applyMove(board, move, botPlayer);
      final score = _minimax(tempBoard, 0, false, botPlayer, opponent);
      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
    }

    return bestMove != -1 ? bestMove : _getRandomMove(getValidMoves(board));
  }

  int _minimax(
    List<Player> board,
    int depth,
    bool isMaximizing,
    Player botPlayer,
    Player opponent,
  ) {
    final result = getWinner(board);
    if (result.winner == botPlayer) return 10 - depth;
    if (result.winner == opponent) return depth - 10;
    if (result.winner == Player.none) return 0;

    if (isMaximizing) {
      int bestScore = -1000;
      for (final move in getValidMoves(board)) {
        final tempBoard = applyMove(board, move, botPlayer);
        final score = _minimax(tempBoard, depth + 1, false, botPlayer, opponent);
        bestScore = max(bestScore, score);
      }
      return bestScore;
    } else {
      int bestScore = 1000;
      for (final move in getValidMoves(board)) {
        final tempBoard = applyMove(board, move, opponent);
        final score = _minimax(tempBoard, depth + 1, true, botPlayer, opponent);
        bestScore = min(bestScore, score);
      }
      return bestScore;
    }
  }
}
