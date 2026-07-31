import '../../../../shared/enums/difficulty.dart';
import '../../../../shared/enums/player.dart';
import '../entities/winner_result.dart';

abstract class GameEngine {
  List<int> getValidMoves(List<Player> board);
  List<Player> applyMove(List<Player> board, int index, Player player);
  WinnerResult getWinner(List<Player> board);
  int getBestMove(List<Player> board, Player botPlayer, Difficulty difficulty);
}
