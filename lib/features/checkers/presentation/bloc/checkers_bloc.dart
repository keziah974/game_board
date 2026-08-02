import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/enums/game_type.dart';
import '../../../../shared/enums/player.dart';
import '../../../profile_stats/domain/repositories/profile_stats_repository.dart';
import '../../domain/entities/checkers_move.dart';
import '../../domain/entities/checkers_winner_result.dart';
import '../../domain/repositories/checkers_game_engine.dart';
import 'checkers_event.dart';
import 'checkers_state.dart';

class CheckersBloc extends Bloc<CheckersEvent, CheckersState> {
  final CheckersGameEngine gameEngine;
  final ProfileStatsRepository? profileStatsRepository;

  CheckersBloc({
    required this.gameEngine,
    this.profileStatsRepository,
  }) : super(CheckersState.initial()) {
    on<CheckersStarted>(_onCheckersStarted);
    on<CheckersPieceSelected>(_onCheckersPieceSelected);
    on<CheckersMovePlayed>(_onCheckersMovePlayed);
    on<InternalCheckersBotTurnTriggered>(_onInternalCheckersBotTurnTriggered);
    on<CheckersReset>(_onCheckersReset);
  }

  void _onCheckersStarted(
    CheckersStarted event,
    Emitter<CheckersState> emit,
  ) {
    final initialPieces = gameEngine.getInitialPieces(boardSize: event.boardSize);
    final mandatory = gameEngine.getMandatoryCaptures(
      initialPieces,
      Player.player1,
      boardSize: event.boardSize,
    );

    emit(
      CheckersState.initial(boardSize: event.boardSize).copyWith(
        pieces: initialPieces,
        isOnePlayer: event.isOnePlayer,
        difficulty: event.difficulty,
        humanPlayer: event.humanPlayer,
        userId: event.userId,
        mandatoryCaptures: mandatory,
      ),
    );

    // Si le Bot doit démarrer (l'humain a choisi les pièces noires / Player.player2)
    if (event.isOnePlayer && event.humanPlayer != Player.player1) {
      add(const InternalCheckersBotTurnTriggered());
    }
  }

  void _onCheckersPieceSelected(
    CheckersPieceSelected event,
    Emitter<CheckersState> emit,
  ) {
    if (state.isGameOver || state.isBotThinking) return;

    // Si une rafle est en cours, impossible de sélectionner une autre pièce
    if (state.activeSequenceCell != null && state.activeSequenceCell != event.cell) {
      return;
    }

    // Prise obligatoire : restriction aux pièces qui peuvent manger
    if (state.mandatoryCaptures.isNotEmpty && !state.mandatoryCaptures.contains(event.cell)) {
      return;
    }

    final moves = gameEngine.getValidMovesForPiece(
      state.pieces,
      event.cell,
      state.currentPlayer,
      boardSize: state.boardSize,
      activeSequenceCell: state.activeSequenceCell,
    );

    emit(
      state.copyWith(
        selectedCell: () => event.cell,
        validMoves: moves.map((m) => m.toCell).toList(),
      ),
    );
  }

  Future<void> _onCheckersMovePlayed(
    CheckersMovePlayed event,
    Emitter<CheckersState> emit,
  ) async {
    if (state.isGameOver || state.isBotThinking || state.selectedCell == null) return;

    final fromCell = state.selectedCell!;
    final moves = gameEngine.getValidMovesForPiece(
      state.pieces,
      fromCell,
      state.currentPlayer,
      boardSize: state.boardSize,
      activeSequenceCell: state.activeSequenceCell,
    );

    final move = moves.firstWhere(
      (m) => m.toCell == event.toCell,
      orElse: () => CheckersMove(fromCell: fromCell, toCell: event.toCell),
    );

    final newPieces = gameEngine.applyMove(
      state.pieces,
      move,
      boardSize: state.boardSize,
    );

    // Vérification d'une rafle (multi-capture continue pour la même pièce)
    bool canCaptureAgain = false;
    if (move.isCapture) {
      final furtherMoves = gameEngine.getValidMovesForPiece(
        newPieces,
        event.toCell,
        state.currentPlayer,
        boardSize: state.boardSize,
        activeSequenceCell: event.toCell,
      );
      canCaptureAgain = furtherMoves.any((m) => m.isCapture);
    }

    if (canCaptureAgain) {
      final furtherMoves = gameEngine.getValidMovesForPiece(
        newPieces,
        event.toCell,
        state.currentPlayer,
        boardSize: state.boardSize,
        activeSequenceCell: event.toCell,
      );

      emit(
        state.copyWith(
          pieces: newPieces,
          selectedCell: () => event.toCell,
          validMoves: furtherMoves.map((m) => m.toCell).toList(),
          mandatoryCaptures: [event.toCell],
          activeSequenceCell: () => event.toCell,
        ),
      );
      return;
    }

    // Fin du tour, passage au joueur suivant
    final nextPlayer = state.currentPlayer == Player.player1 ? Player.player2 : Player.player1;
    final winnerResult = gameEngine.getWinner(newPieces, nextPlayer, boardSize: state.boardSize);

    if (winnerResult.winner != null) {
      _handleGameOver(emit, newPieces, winnerResult);
      return;
    }

    final mandatory = gameEngine.getMandatoryCaptures(
      newPieces,
      nextPlayer,
      boardSize: state.boardSize,
    );

    emit(
      state.copyWith(
        pieces: newPieces,
        currentPlayer: nextPlayer,
        selectedCell: () => null,
        validMoves: const [],
        mandatoryCaptures: mandatory,
        activeSequenceCell: () => null,
      ),
    );

    if (state.isOnePlayer && nextPlayer != state.humanPlayer) {
      add(const InternalCheckersBotTurnTriggered());
    }
  }

  Future<void> _onInternalCheckersBotTurnTriggered(
    InternalCheckersBotTurnTriggered event,
    Emitter<CheckersState> emit,
  ) async {
    if (state.isGameOver) return;

    emit(state.copyWith(isBotThinking: true));

    // Réflexion visuelle de l'IA (450 ms)
    await Future.delayed(const Duration(milliseconds: 450));

    final botPlayer = state.humanPlayer == Player.player1 ? Player.player2 : Player.player1;
    var currentPieces = state.pieces;
    String? currentSequenceCell = state.activeSequenceCell;

    while (true) {
      final botMove = gameEngine.getBestMove(
        currentPieces,
        botPlayer,
        state.difficulty,
        boardSize: state.boardSize,
        activeSequenceCell: currentSequenceCell,
      );

      if (botMove == null) break;

      currentPieces = gameEngine.applyMove(
        currentPieces,
        botMove,
        boardSize: state.boardSize,
      );

      // Si le coup était une capture, vérifier la possibilité d'enchaîner une rafle
      if (botMove.isCapture) {
        final furtherMoves = gameEngine.getValidMovesForPiece(
          currentPieces,
          botMove.toCell,
          botPlayer,
          boardSize: state.boardSize,
          activeSequenceCell: botMove.toCell,
        );
        if (furtherMoves.any((m) => m.isCapture)) {
          currentSequenceCell = botMove.toCell;
          emit(
            state.copyWith(
              pieces: currentPieces,
              selectedCell: () => botMove.toCell,
              activeSequenceCell: () => botMove.toCell,
            ),
          );
          await Future.delayed(const Duration(milliseconds: 350));
          continue;
        }
      }

      break;
    }

    final winnerResult = gameEngine.getWinner(
      currentPieces,
      state.humanPlayer,
      boardSize: state.boardSize,
    );

    if (winnerResult.winner != null) {
      emit(state.copyWith(isBotThinking: false));
      _handleGameOver(emit, currentPieces, winnerResult);
      return;
    }

    final mandatory = gameEngine.getMandatoryCaptures(
      currentPieces,
      state.humanPlayer,
      boardSize: state.boardSize,
    );

    emit(
      state.copyWith(
        pieces: currentPieces,
        currentPlayer: state.humanPlayer,
        selectedCell: () => null,
        validMoves: const [],
        mandatoryCaptures: mandatory,
        activeSequenceCell: () => null,
        isBotThinking: false,
      ),
    );
  }

  void _onCheckersReset(
    CheckersReset event,
    Emitter<CheckersState> emit,
  ) {
    final initialPieces = gameEngine.getInitialPieces(boardSize: state.boardSize);
    final mandatory = gameEngine.getMandatoryCaptures(
      initialPieces,
      Player.player1,
      boardSize: state.boardSize,
    );

    final resetState = state.copyWith(
      pieces: initialPieces,
      currentPlayer: Player.player1,
      selectedCell: () => null,
      validMoves: const [],
      mandatoryCaptures: mandatory,
      activeSequenceCell: () => null,
      isBotThinking: false,
      gameResult: const CheckersWinnerResult(winner: null),
    );

    emit(resetState);

    if (resetState.isOnePlayer && resetState.humanPlayer != Player.player1) {
      add(const InternalCheckersBotTurnTriggered());
    }
  }

  void _handleGameOver(
    Emitter<CheckersState> emit,
    Map<String, String> finalPieces,
    CheckersWinnerResult winnerResult,
  ) {
    int newScoreP1 = state.scoreP1;
    int newScoreP2 = state.scoreP2;
    int newStreak = state.currentStreak;

    final winner = winnerResult.winner;
    if (winner == Player.player1) {
      newScoreP1 += 1;
    } else if (winner == Player.player2) {
      newScoreP2 += 1;
    }

    if (state.isOnePlayer) {
      if (winner == state.humanPlayer) {
        newStreak += 1;
      } else if (winner != Player.none) {
        newStreak = 0;
      }
    }

    // Calcul des pièces restantes du gagnant pour le record (ex : "8 pièces restantes")
    int remainingCount = 0;
    if (winner != null && winner != Player.none) {
      remainingCount = finalPieces.values
          .where((p) => winner == Player.player1 ? (p == 'w' || p == 'W') : (p == 'b' || p == 'B'))
          .length;
    }

    emit(
      state.copyWith(
        pieces: finalPieces,
        gameResult: winnerResult,
        scoreP1: newScoreP1,
        scoreP2: newScoreP2,
        currentStreak: newStreak,
        isBotThinking: false,
      ),
    );

    if (state.userId != null && profileStatsRepository != null) {
      _updateFirestoreStats(winner, remainingCount);
    }
  }

  Future<void> _updateFirestoreStats(Player? winner, int remainingCount) async {
    try {
      final currentStats = await profileStatsRepository!.getUserStats(state.userId!);
      int wins = currentStats.wins;
      int losses = currentStats.losses;
      int draws = currentStats.draws;
      final bestScores = Map<GameType, String>.from(currentStats.bestScores);

      if (winner == state.humanPlayer) {
        wins += 1;
        bestScores[GameType.checkers] = '$remainingCount pièce${remainingCount > 1 ? 's' : ''} restante${remainingCount > 1 ? 's' : ''}';
      } else if (winner == Player.none) {
        draws += 1;
      } else {
        losses += 1;
      }

      final updatedStats = currentStats.copyWith(
        wins: wins,
        losses: losses,
        draws: draws,
        bestScores: bestScores,
      );

      await profileStatsRepository!.updateUserStats(updatedStats);
    } catch (_) {}
  }
}
