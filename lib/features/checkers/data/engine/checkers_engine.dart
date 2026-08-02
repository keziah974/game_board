import 'dart:math';

import '../../../../shared/enums/difficulty.dart';
import '../../../../shared/enums/player.dart';
import '../../domain/entities/checkers_move.dart';
import '../../domain/entities/checkers_winner_result.dart';
import '../../domain/repositories/checkers_game_engine.dart';

class CheckersEngine implements CheckersGameEngine {
  final Random _random = Random();

  String _cellKey(int row, int col) => 'r${row}c$col';

  (int, int) _parseCell(String cell) {
    final rIndex = cell.indexOf('r');
    final cIndex = cell.indexOf('c');
    final row = int.parse(cell.substring(rIndex + 1, cIndex));
    final col = int.parse(cell.substring(cIndex + 1));
    return (row, col);
  }

  bool _isWhite(String piece) => piece == 'w' || piece == 'W';
  bool _isBlack(String piece) => piece == 'b' || piece == 'B';
  bool _isKing(String piece) => piece == 'W' || piece == 'B';

  bool _belongsTo(String piece, Player player) {
    if (piece.isEmpty) return false;
    if (player == Player.player1) return _isWhite(piece);
    if (player == Player.player2) return _isBlack(piece);
    return false;
  }

  @override
  Map<String, String> getInitialPieces({int boardSize = 10}) {
    final pieces = <String, String>{};
    // Rangées du haut pour le joueur 2 (Noirs 'b')
    for (int r = 0; r < (boardSize == 10 ? 4 : 3); r++) {
      for (int c = 0; c < boardSize; c++) {
        if ((r + c) % 2 == 1) {
          pieces[_cellKey(r, c)] = 'b';
        }
      }
    }
    // Rangées du bas pour le joueur 1 (Blancs 'w')
    for (int r = boardSize - (boardSize == 10 ? 4 : 3); r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        if ((r + c) % 2 == 1) {
          pieces[_cellKey(r, c)] = 'w';
        }
      }
    }
    return pieces;
  }

  @override
  List<String> getMandatoryCaptures(
    Map<String, String> pieces,
    Player player, {
    int boardSize = 10,
  }) {
    final capturingCells = <String>[];
    pieces.forEach((cell, piece) {
      if (_belongsTo(piece, player)) {
        final moves = _getRawMovesForPiece(pieces, cell, boardSize: boardSize);
        if (moves.any((m) => m.isCapture)) {
          capturingCells.add(cell);
        }
      }
    });
    return capturingCells;
  }

  @override
  List<CheckersMove> getValidMovesForPiece(
    Map<String, String> pieces,
    String fromCell,
    Player player, {
    int boardSize = 10,
    String? activeSequenceCell,
  }) {
    // Si une rafle est en cours, seule la pièce active peut continuer à capturer
    if (activeSequenceCell != null && activeSequenceCell != fromCell) {
      return const [];
    }

    final piece = pieces[fromCell];
    if (piece == null || !_belongsTo(piece, player)) {
      return const [];
    }

    final allCapturesExist = getMandatoryCaptures(pieces, player, boardSize: boardSize).isNotEmpty;
    final pieceMoves = _getRawMovesForPiece(pieces, fromCell, boardSize: boardSize);

    if (activeSequenceCell != null) {
      // Forcer uniquement les mouvements de prise pour la rafle
      return pieceMoves.where((m) => m.isCapture).toList();
    }

    if (allCapturesExist) {
      // Prise obligatoire : restreindre aux seuls coups de capture
      return pieceMoves.where((m) => m.isCapture).toList();
    }

    return pieceMoves;
  }

  @override
  List<CheckersMove> getAllValidMoves(
    Map<String, String> pieces,
    Player player, {
    int boardSize = 10,
    String? activeSequenceCell,
  }) {
    final allMoves = <CheckersMove>[];
    if (activeSequenceCell != null) {
      return getValidMovesForPiece(
        pieces,
        activeSequenceCell,
        player,
        boardSize: boardSize,
        activeSequenceCell: activeSequenceCell,
      );
    }

    final mandatory = getMandatoryCaptures(pieces, player, boardSize: boardSize);
    pieces.forEach((cell, piece) {
      if (_belongsTo(piece, player)) {
        if (mandatory.isNotEmpty && !mandatory.contains(cell)) {
          return;
        }
        allMoves.addAll(
          getValidMovesForPiece(
            pieces,
            cell,
            player,
            boardSize: boardSize,
            activeSequenceCell: activeSequenceCell,
          ),
        );
      }
    });

    return allMoves;
  }

  List<CheckersMove> _getRawMovesForPiece(
    Map<String, String> pieces,
    String fromCell, {
    required int boardSize,
  }) {
    final piece = pieces[fromCell];
    if (piece == null) return const [];

    final moves = <CheckersMove>[];
    final (row, col) = _parseCell(fromCell);
    final isKing = _isKing(piece);
    final isWhite = _isWhite(piece);

    final directions = [
      (-1, -1), (-1, 1), (1, -1), (1, 1),
    ];

    final forwardDirs = isWhite
        ? [(-1, -1), (-1, 1)]
        : [(1, -1), (1, 1)];

    if (!isKing) {
      // 1. Déplacements simples (uniquement vers l'avant)
      for (final (dr, dc) in forwardDirs) {
        final nr = row + dr;
        final nc = col + dc;
        if (nr >= 0 && nr < boardSize && nc >= 0 && nc < boardSize) {
          final targetKey = _cellKey(nr, nc);
          if (!pieces.containsKey(targetKey)) {
            moves.add(CheckersMove(fromCell: fromCell, toCell: targetKey));
          }
        }
      }

      // 2. Prises (avant et arrière)
      for (final (dr, dc) in directions) {
        final midR = row + dr;
        final midC = col + dc;
        final landR = row + 2 * dr;
        final landC = col + 2 * dc;

        if (landR >= 0 && landR < boardSize && landC >= 0 && landC < boardSize) {
          final midKey = _cellKey(midR, midC);
          final landKey = _cellKey(landR, landC);
          final midPiece = pieces[midKey];

          if (midPiece != null &&
              _belongsTo(midPiece, isWhite ? Player.player2 : Player.player1) &&
              !pieces.containsKey(landKey)) {
            moves.add(
              CheckersMove(
                fromCell: fromCell,
                toCell: landKey,
                capturedCell: midKey,
              ),
            );
          }
        }
      }
    } else {
      // Logique pour les Dames (déplacement libre le long des diagonales)
      for (final (dr, dc) in directions) {
        int r = row + dr;
        int c = col + dc;
        String? captured;

        while (r >= 0 && r < boardSize && c >= 0 && c < boardSize) {
          final currentKey = _cellKey(r, c);
          final currentPiece = pieces[currentKey];

          if (currentPiece == null) {
            moves.add(
              CheckersMove(
                fromCell: fromCell,
                toCell: currentKey,
                capturedCell: captured,
              ),
            );
          } else if (_belongsTo(currentPiece, isWhite ? Player.player1 : Player.player2)) {
            break; // Bloqué par sa propre pièce
          } else {
            // Rencontre d'une pièce adverse
            if (captured != null) break; // Déjà une pièce capturée sur la même diagonale
            captured = currentKey;
          }
          r += dr;
          c += dc;
        }
      }
    }

    return moves;
  }

  @override
  Map<String, String> applyMove(
    Map<String, String> pieces,
    CheckersMove move, {
    int boardSize = 10,
  }) {
    final newPieces = Map<String, String>.from(pieces);
    String piece = newPieces.remove(move.fromCell)!;

    if (move.capturedCell != null) {
      newPieces.remove(move.capturedCell);
    }

    final (toRow, _) = _parseCell(move.toCell);

    // Promotion en Dame
    if (piece == 'w' && toRow == 0) {
      piece = 'W';
    } else if (piece == 'b' && toRow == boardSize - 1) {
      piece = 'B';
    }

    newPieces[move.toCell] = piece;
    return newPieces;
  }

  @override
  CheckersWinnerResult getWinner(
    Map<String, String> pieces,
    Player currentPlayerTurn, {
    int boardSize = 10,
  }) {
    bool hasWhite = pieces.values.any(_isWhite);
    bool hasBlack = pieces.values.any(_isBlack);

    if (!hasWhite) return const CheckersWinnerResult(winner: Player.player2);
    if (!hasBlack) return const CheckersWinnerResult(winner: Player.player1);

    final currentMoves = getAllValidMoves(pieces, currentPlayerTurn, boardSize: boardSize);
    if (currentMoves.isEmpty) {
      // Le joueur courant ne peut plus jouer -> Défaite
      final opponent = currentPlayerTurn == Player.player1 ? Player.player2 : Player.player1;
      return CheckersWinnerResult(winner: opponent);
    }

    return const CheckersWinnerResult(winner: null);
  }

  @override
  CheckersMove? getBestMove(
    Map<String, String> pieces,
    Player botPlayer,
    Difficulty difficulty, {
    int boardSize = 10,
    String? activeSequenceCell,
  }) {
    final validMoves = getAllValidMoves(
      pieces,
      botPlayer,
      boardSize: boardSize,
      activeSequenceCell: activeSequenceCell,
    );

    if (validMoves.isEmpty) return null;

    switch (difficulty) {
      case Difficulty.easy:
        return validMoves[_random.nextInt(validMoves.length)];
      case Difficulty.medium:
        return _getMinimaxMove(
          pieces,
          botPlayer,
          depth: 2,
          boardSize: boardSize,
          activeSequenceCell: activeSequenceCell,
        );
      case Difficulty.hard:
        return _getMinimaxMove(
          pieces,
          botPlayer,
          depth: 4,
          boardSize: boardSize,
          activeSequenceCell: activeSequenceCell,
        );
    }
  }

  CheckersMove? _getMinimaxMove(
    Map<String, String> pieces,
    Player botPlayer, {
    required int depth,
    required int boardSize,
    String? activeSequenceCell,
  }) {
    final validMoves = getAllValidMoves(
      pieces,
      botPlayer,
      boardSize: boardSize,
      activeSequenceCell: activeSequenceCell,
    );
    if (validMoves.isEmpty) return null;

    int bestScore = -1000000;
    CheckersMove bestMove = validMoves.first;
    final opponent = botPlayer == Player.player1 ? Player.player2 : Player.player1;

    for (final move in validMoves) {
      final nextPieces = applyMove(pieces, move, boardSize: boardSize);
      final score = _alphaBeta(
        nextPieces,
        depth - 1,
        -10000000,
        10000000,
        false,
        botPlayer,
        opponent,
        boardSize,
      );
      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
    }

    return bestMove;
  }

  int _alphaBeta(
    Map<String, String> pieces,
    int depth,
    int alpha,
    int beta,
    bool isMaximizing,
    Player botPlayer,
    Player opponent,
    int boardSize,
  ) {
    final currentTurn = isMaximizing ? botPlayer : opponent;
    final winnerResult = getWinner(pieces, currentTurn, boardSize: boardSize);

    if (winnerResult.winner == botPlayer) return 100000 + depth;
    if (winnerResult.winner == opponent) return -100000 - depth;
    if (depth == 0) return _evaluatePieces(pieces, botPlayer, opponent);

    final moves = getAllValidMoves(pieces, currentTurn, boardSize: boardSize);
    if (moves.isEmpty) {
      return isMaximizing ? -100000 : 100000;
    }

    if (isMaximizing) {
      int value = -1000000;
      for (final move in moves) {
        final tempBoard = applyMove(pieces, move, boardSize: boardSize);
        value = max(
          value,
          _alphaBeta(tempBoard, depth - 1, alpha, beta, false, botPlayer, opponent, boardSize),
        );
        alpha = max(alpha, value);
        if (alpha >= beta) break;
      }
      return value;
    } else {
      int value = 1000000;
      for (final move in moves) {
        final tempBoard = applyMove(pieces, move, boardSize: boardSize);
        value = min(
          value,
          _alphaBeta(tempBoard, depth - 1, alpha, beta, true, botPlayer, opponent, boardSize),
        );
        beta = min(beta, value);
        if (alpha >= beta) break;
      }
      return value;
    }
  }

  int _evaluatePieces(Map<String, String> pieces, Player botPlayer, Player opponent) {
    int score = 0;
    pieces.forEach((cell, piece) {
      int pieceValue = _isKing(piece) ? 30 : 10;
      if (_belongsTo(piece, botPlayer)) {
        score += pieceValue;
      } else {
        score -= pieceValue;
      }
    });
    return score;
  }
}
