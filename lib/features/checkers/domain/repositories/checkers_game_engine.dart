import '../../../../shared/enums/difficulty.dart';
import '../../../../shared/enums/player.dart';
import '../entities/checkers_move.dart';
import '../entities/checkers_winner_result.dart';

abstract class CheckersGameEngine {
  Map<String, String> getInitialPieces({int boardSize = 10});

  List<String> getMandatoryCaptures(
    Map<String, String> pieces,
    Player player, {
    int boardSize = 10,
  });

  List<CheckersMove> getValidMovesForPiece(
    Map<String, String> pieces,
    String fromCell,
    Player player, {
    int boardSize = 10,
    String? activeSequenceCell,
  });

  List<CheckersMove> getAllValidMoves(
    Map<String, String> pieces,
    Player player, {
    int boardSize = 10,
    String? activeSequenceCell,
  });

  Map<String, String> applyMove(
    Map<String, String> pieces,
    CheckersMove move, {
    int boardSize = 10,
  });

  CheckersWinnerResult getWinner(
    Map<String, String> pieces,
    Player currentPlayerTurn, {
    int boardSize = 10,
  });

  CheckersMove? getBestMove(
    Map<String, String> pieces,
    Player botPlayer,
    Difficulty difficulty, {
    int boardSize = 10,
    String? activeSequenceCell,
  });
}
