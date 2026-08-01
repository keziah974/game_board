import '../../../../shared/enums/difficulty.dart';
import '../../../../shared/enums/player.dart';
import '../entities/connect4_winner_result.dart';

abstract class Connect4GameEngine {
  List<int> getValidMoves(List<List<Player>> grid);
  List<List<Player>> applyMove(List<List<Player>> grid, int col, Player player);
  Connect4WinnerResult getWinner(List<List<Player>> grid);
  int getBestMove(List<List<Player>> grid, Player botPlayer, Difficulty difficulty);
}
