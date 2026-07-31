import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/enums/game_type.dart';
import '../../../../shared/enums/player.dart';
import '../../../profile_stats/domain/repositories/profile_stats_repository.dart';
import '../../domain/entities/winner_result.dart';
import '../../domain/repositories/game_engine.dart';
import 'tictactoe_event.dart';
import 'tictactoe_state.dart';

class TicTacToeBloc extends Bloc<TicTacToeEvent, TicTacToeState> {
  final GameEngine gameEngine;
  final ProfileStatsRepository? profileStatsRepository;

  TicTacToeBloc({
    required this.gameEngine,
    this.profileStatsRepository,
  }) : super(TicTacToeState.initial()) {
    on<TicTacToeStarted>(_onTicTacToeStarted);
    on<MovePlayed>(_onMovePlayed);
    on<InternalBotTurnTriggered>(_onInternalBotTurnTriggered);
    on<GameReset>(_onGameReset);
  }

  void _onTicTacToeStarted(
    TicTacToeStarted event,
    Emitter<TicTacToeState> emit,
  ) {
    emit(
      TicTacToeState.initial().copyWith(
        isOnePlayer: event.isOnePlayer,
        difficulty: event.difficulty,
        humanPlayer: event.humanPlayer,
        userId: event.userId,
      ),
    );

    // Si 1 Joueur et le bot doit jouer en premier (l'humain a choisi le camp 2)
    if (event.isOnePlayer && event.humanPlayer != Player.player1) {
      add(const InternalBotTurnTriggered());
    }
  }

  Future<void> _onMovePlayed(
    MovePlayed event,
    Emitter<TicTacToeState> emit,
  ) async {
    if (state.isGameOver || state.isBotThinking) return;
    if (state.board[event.index] != Player.none) return;

    final newBoard = gameEngine.applyMove(
      state.board,
      event.index,
      state.currentPlayer,
    );
    final winnerResult = gameEngine.getWinner(newBoard);

    if (winnerResult.winner != null) {
      _handleGameOver(emit, newBoard, winnerResult);
      return;
    }

    final nextPlayer = state.currentPlayer == Player.player1
        ? Player.player2
        : Player.player1;

    emit(
      state.copyWith(
        board: newBoard,
        currentPlayer: nextPlayer,
      ),
    );

    // Si mode 1 Joueur et c'est au tour du Bot
    if (state.isOnePlayer && nextPlayer != state.humanPlayer) {
      add(const InternalBotTurnTriggered());
    }
  }

  Future<void> _onInternalBotTurnTriggered(
    InternalBotTurnTriggered event,
    Emitter<TicTacToeState> emit,
  ) async {
    if (state.isGameOver) return;

    emit(state.copyWith(isBotThinking: true));

    // Délai artificiel pour l'animation d'IA (450 ms)
    await Future.delayed(const Duration(milliseconds: 450));

    final botPlayer = state.humanPlayer == Player.player1
        ? Player.player2
        : Player.player1;
    final botMoveIndex = gameEngine.getBestMove(
      state.board,
      botPlayer,
      state.difficulty,
    );

    if (botMoveIndex == -1) {
      emit(state.copyWith(isBotThinking: false));
      return;
    }

    final newBoard = gameEngine.applyMove(
      state.board,
      botMoveIndex,
      botPlayer,
    );
    final winnerResult = gameEngine.getWinner(newBoard);

    if (winnerResult.winner != null) {
      emit(state.copyWith(isBotThinking: false));
      _handleGameOver(emit, newBoard, winnerResult);
      return;
    }

    emit(
      state.copyWith(
        board: newBoard,
        currentPlayer: state.humanPlayer,
        isBotThinking: false,
      ),
    );
  }

  void _onGameReset(
    GameReset event,
    Emitter<TicTacToeState> emit,
  ) {
    final resetState = state.copyWith(
      board: List.filled(9, Player.none),
      currentPlayer: Player.player1,
      isBotThinking: false,
      gameResult: const WinnerResult(winner: null, winningLine: null),
    );
    emit(resetState);

    if (resetState.isOnePlayer && resetState.humanPlayer != Player.player1) {
      add(const InternalBotTurnTriggered());
    }
  }

  void _handleGameOver(
    Emitter<TicTacToeState> emit,
    List<Player> finalBoard,
    WinnerResult winnerResult,
  ) async {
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

    emit(
      state.copyWith(
        board: finalBoard,
        gameResult: winnerResult,
        scoreP1: newScoreP1,
        scoreP2: newScoreP2,
        currentStreak: newStreak,
        isBotThinking: false,
      ),
    );

    // Mettre à jour les statistiques Firestore
    if (state.userId != null && profileStatsRepository != null) {
      _updateFirestoreStats(winner, newStreak);
    }
  }

  Future<void> _updateFirestoreStats(Player? winner, int currentStreak) async {
    try {
      final currentStats =
          await profileStatsRepository!.getUserStats(state.userId!);
      int wins = currentStats.wins;
      int losses = currentStats.losses;
      int draws = currentStats.draws;
      final bestScores = Map<GameType, String>.from(currentStats.bestScores);

      if (winner == state.humanPlayer) {
        wins += 1;
        final currentRecordStr = bestScores[GameType.ticTacToe] ?? '';
        int currentRecordStreak = 0;
        final match = RegExp(r'\d+').firstMatch(currentRecordStr);
        if (match != null) {
          currentRecordStreak = int.tryParse(match.group(0)!) ?? 0;
        }

        if (currentStreak > currentRecordStreak) {
          bestScores[GameType.ticTacToe] =
              'Série de $currentStreak victoire${currentStreak > 1 ? 's' : ''}';
        }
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
