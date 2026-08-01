import 'dart:math';
import '../../../../shared/enums/difficulty.dart';
import '../../../../shared/enums/player.dart';
import '../../domain/entities/connect4_winner_result.dart';
import '../../domain/repositories/connect4_game_engine.dart';

class Connect4Engine implements Connect4GameEngine {
  static const int rows = 6;
  static const int columns = 7;

  final Random _random = Random();

  @override
  List<int> getValidMoves(List<List<Player>> grid) {
    final valid = <int>[];
    // Privilégier les colonnes centrales pour la recherche (optimisation alpha-beta)
    final colOrder = [3, 2, 4, 1, 5, 0, 6];
    for (final c in colOrder) {
      if (grid[0][c] == Player.none) {
        valid.add(c);
      }
    }
    return valid;
  }

  @override
  List<List<Player>> applyMove(List<List<Player>> grid, int col, Player player) {
    final newGrid = List.generate(
      rows,
      (r) => List<Player>.from(grid[r]),
    );

    for (int r = rows - 1; r >= 0; r--) {
      if (newGrid[r][col] == Player.none) {
        newGrid[r][col] = player;
        break;
      }
    }
    return newGrid;
  }

  @override
  Connect4WinnerResult getWinner(List<List<Player>> grid) {
    // 1. Horizontales
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < columns - 3; c++) {
        final p = grid[r][c];
        if (p != Player.none &&
            p == grid[r][c + 1] &&
            p == grid[r][c + 2] &&
            p == grid[r][c + 3]) {
          return Connect4WinnerResult(
            winner: p,
            winningCells: [
              r * columns + c,
              r * columns + (c + 1),
              r * columns + (c + 2),
              r * columns + (c + 3),
            ],
          );
        }
      }
    }

    // 2. Verticales
    for (int r = 0; r < rows - 3; r++) {
      for (int c = 0; c < columns; c++) {
        final p = grid[r][c];
        if (p != Player.none &&
            p == grid[r + 1][c] &&
            p == grid[r + 2][c] &&
            p == grid[r + 3][c]) {
          return Connect4WinnerResult(
            winner: p,
            winningCells: [
              r * columns + c,
              (r + 1) * columns + c,
              (r + 2) * columns + c,
              (r + 3) * columns + c,
            ],
          );
        }
      }
    }

    // 3. Diagonales ascendantes (du bas-gauche vers le haut-droite)
    for (int r = 3; r < rows; r++) {
      for (int c = 0; c < columns - 3; c++) {
        final p = grid[r][c];
        if (p != Player.none &&
            p == grid[r - 1][c + 1] &&
            p == grid[r - 2][c + 2] &&
            p == grid[r - 3][c + 3]) {
          return Connect4WinnerResult(
            winner: p,
            winningCells: [
              r * columns + c,
              (r - 1) * columns + (c + 1),
              (r - 2) * columns + (c + 2),
              (r - 3) * columns + (c + 3),
            ],
          );
        }
      }
    }

    // 4. Diagonales descendantes (du haut-gauche vers le bas-droite)
    for (int r = 0; r < rows - 3; r++) {
      for (int c = 0; c < columns - 3; c++) {
        final p = grid[r][c];
        if (p != Player.none &&
            p == grid[r + 1][c + 1] &&
            p == grid[r + 2][c + 2] &&
            p == grid[r + 3][c + 3]) {
          return Connect4WinnerResult(
            winner: p,
            winningCells: [
              r * columns + c,
              (r + 1) * columns + (c + 1),
              (r + 2) * columns + (c + 2),
              (r + 3) * columns + (c + 3),
            ],
          );
        }
      }
    }

    // Match nul si la première ligne (haut) est pleine
    bool isFull = true;
    for (int c = 0; c < columns; c++) {
      if (grid[0][c] == Player.none) {
        isFull = false;
        break;
      }
    }

    if (isFull) {
      return const Connect4WinnerResult(winner: Player.none, winningCells: null);
    }

    return const Connect4WinnerResult(winner: null, winningCells: null);
  }

  @override
  int getBestMove(
    List<List<Player>> grid,
    Player botPlayer,
    Difficulty difficulty,
  ) {
    final validMoves = getValidMoves(grid);
    if (validMoves.isEmpty) return -1;

    switch (difficulty) {
      case Difficulty.easy:
        return validMoves[_random.nextInt(validMoves.length)];
      case Difficulty.medium:
        return _getMinimaxMove(grid, botPlayer, depth: 3);
      case Difficulty.hard:
        return _getMinimaxMove(grid, botPlayer, depth: 6);
    }
  }

  int _getMinimaxMove(List<List<Player>> grid, Player botPlayer, {required int depth}) {
    int bestScore = -100000000;
    int bestMove = getValidMoves(grid).first;
    final opponent = botPlayer == Player.player1 ? Player.player2 : Player.player1;

    for (final col in getValidMoves(grid)) {
      final tempGrid = applyMove(grid, col, botPlayer);
      final score = _alphaBeta(
        tempGrid,
        depth - 1,
        -1000000000,
        1000000000,
        false,
        botPlayer,
        opponent,
      );
      if (score > bestScore) {
        bestScore = score;
        bestMove = col;
      }
    }
    return bestMove;
  }

  int _alphaBeta(
    List<List<Player>> grid,
    int depth,
    int alpha,
    int beta,
    bool isMaximizing,
    Player botPlayer,
    Player opponent,
  ) {
    final winnerResult = getWinner(grid);
    if (winnerResult.winner == botPlayer) return 10000000 + depth;
    if (winnerResult.winner == opponent) return -10000000 - depth;
    if (winnerResult.winner == Player.none) return 0;
    if (depth == 0) return _evaluateGrid(grid, botPlayer, opponent);

    final moves = getValidMoves(grid);

    if (isMaximizing) {
      int value = -100000000;
      for (final col in moves) {
        final tempGrid = applyMove(grid, col, botPlayer);
        value = max(
          value,
          _alphaBeta(tempGrid, depth - 1, alpha, beta, false, botPlayer, opponent),
        );
        alpha = max(alpha, value);
        if (alpha >= beta) break; // Élagage alpha-beta
      }
      return value;
    } else {
      int value = 100000000;
      for (final col in moves) {
        final tempGrid = applyMove(grid, col, opponent);
        value = min(
          value,
          _alphaBeta(tempGrid, depth - 1, alpha, beta, true, botPlayer, opponent),
        );
        beta = min(beta, value);
        if (alpha >= beta) break; // Élagage alpha-beta
      }
      return value;
    }
  }

  /// Évaluation heuristique du plateau pour l'algorithme Minimax
  int _evaluateGrid(List<List<Player>> grid, Player botPlayer, Player opponent) {
    int score = 0;

    // Bonus pour le contrôle de la colonne centrale
    for (int r = 0; r < rows; r++) {
      if (grid[r][3] == botPlayer) score += 3;
    }

    // Évaluation de toutes les fenêtres de 4 jetons
    // Horizontales
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < columns - 3; c++) {
        final window = [grid[r][c], grid[r][c + 1], grid[r][c + 2], grid[r][c + 3]];
        score += _evaluateWindow(window, botPlayer, opponent);
      }
    }

    // Verticales
    for (int r = 0; r < rows - 3; r++) {
      for (int c = 0; c < columns; c++) {
        final window = [grid[r][c], grid[r + 1][c], grid[r + 2][c], grid[r + 3][c]];
        score += _evaluateWindow(window, botPlayer, opponent);
      }
    }

    // Diagonales ascendantes
    for (int r = 3; r < rows; r++) {
      for (int c = 0; c < columns - 3; c++) {
        final window = [grid[r][c], grid[r - 1][c + 1], grid[r - 2][c + 2], grid[r - 3][c + 3]];
        score += _evaluateWindow(window, botPlayer, opponent);
      }
    }

    // Diagonales descendantes
    for (int r = 0; r < rows - 3; r++) {
      for (int c = 0; c < columns - 3; c++) {
        final window = [grid[r][c], grid[r + 1][c + 1], grid[r + 2][c + 2], grid[r + 3][c + 3]];
        score += _evaluateWindow(window, botPlayer, opponent);
      }
    }

    return score;
  }

  int _evaluateWindow(List<Player> window, Player botPlayer, Player opponent) {
    int botCount = 0;
    int oppCount = 0;
    int emptyCount = 0;

    for (final p in window) {
      if (p == botPlayer) {
        botCount++;
      } else if (p == opponent) {
        oppCount++;
      } else {
        emptyCount++;
      }
    }

    if (botCount == 4) return 1000;
    if (botCount == 3 && emptyCount == 1) return 50;
    if (botCount == 2 && emptyCount == 2) return 10;
    if (oppCount == 3 && emptyCount == 1) return -80;

    return 0;
  }
}
