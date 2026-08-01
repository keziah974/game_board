import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/enums/game_type.dart';
import '../../../../shared/enums/player.dart';
import '../../../profile_stats/domain/repositories/profile_stats_repository.dart';
import '../../domain/entities/connect4_winner_result.dart';
import '../../domain/repositories/connect4_game_engine.dart';
import 'connect4_event.dart';
import 'connect4_state.dart';

class Connect4Bloc extends Bloc<Connect4Event, Connect4State> {
  final Connect4GameEngine gameEngine;
  final ProfileStatsRepository? profileStatsRepository;

  Connect4Bloc({
    required this.gameEngine,
    this.profileStatsRepository,
  }) : super(Connect4State.initial()) {
    on<Connect4Started>(_onConnect4Started);
    on<Connect4ColumnTapped>(_onConnect4ColumnTapped);
    on<InternalConnect4BotTurnTriggered>(_onInternalConnect4BotTurnTriggered);
    on<Connect4Reset>(_onConnect4Reset);
  }

  void _onConnect4Started(
    Connect4Started event,
    Emitter<Connect4State> emit,
  ) {
    emit(
      Connect4State.initial().copyWith(
        isOnePlayer: event.isOnePlayer,
        difficulty: event.difficulty,
        humanPlayer: event.humanPlayer,
        userId: event.userId,
      ),
    );

    if (event.isOnePlayer && event.humanPlayer != Player.player1) {
      add(const InternalConnect4BotTurnTriggered());
    }
  }

  Future<void> _onConnect4ColumnTapped(
    Connect4ColumnTapped event,
    Emitter<Connect4State> emit,
  ) async {
    if (state.isGameOver || state.isBotThinking) return;

    // Colonne pleine ?
    if (state.board[0][event.column] != Player.none) return;

    final newGrid = gameEngine.applyMove(
      state.board,
      event.column,
      state.currentPlayer,
    );
    final winnerResult = gameEngine.getWinner(newGrid);

    if (winnerResult.winner != null) {
      _handleGameOver(emit, newGrid, winnerResult);
      return;
    }

    final nextPlayer = state.currentPlayer == Player.player1
        ? Player.player2
        : Player.player1;

    emit(
      state.copyWith(
        board: newGrid,
        currentPlayer: nextPlayer,
      ),
    );

    if (state.isOnePlayer && nextPlayer != state.humanPlayer) {
      add(const InternalConnect4BotTurnTriggered());
    }
  }

  Future<void> _onInternalConnect4BotTurnTriggered(
    InternalConnect4BotTurnTriggered event,
    Emitter<Connect4State> emit,
  ) async {
    if (state.isGameOver) return;

    emit(state.copyWith(isBotThinking: true));

    // Délai artificiel pour l'animation d'IA (450 ms)
    await Future.delayed(const Duration(milliseconds: 450));

    final botPlayer = state.humanPlayer == Player.player1
        ? Player.player2
        : Player.player1;

    final botCol = gameEngine.getBestMove(
      state.board,
      botPlayer,
      state.difficulty,
    );

    if (botCol == -1) {
      emit(state.copyWith(isBotThinking: false));
      return;
    }

    final newGrid = gameEngine.applyMove(
      state.board,
      botCol,
      botPlayer,
    );
    final winnerResult = gameEngine.getWinner(newGrid);

    if (winnerResult.winner != null) {
      emit(state.copyWith(isBotThinking: false));
      _handleGameOver(emit, newGrid, winnerResult);
      return;
    }

    emit(
      state.copyWith(
        board: newGrid,
        currentPlayer: state.humanPlayer,
        isBotThinking: false,
      ),
    );
  }

  void _onConnect4Reset(
    Connect4Reset event,
    Emitter<Connect4State> emit,
  ) {
    final resetState = state.copyWith(
      board: List.generate(6, (_) => List.filled(7, Player.none)),
      currentPlayer: Player.player1,
      isBotThinking: false,
      gameResult: const Connect4WinnerResult(winner: null, winningCells: null),
    );
    emit(resetState);

    if (resetState.isOnePlayer && resetState.humanPlayer != Player.player1) {
      add(const InternalConnect4BotTurnTriggered());
    }
  }

  void _handleGameOver(
    Emitter<Connect4State> emit,
    List<List<Player>> finalGrid,
    Connect4WinnerResult winnerResult,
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

    emit(
      state.copyWith(
        board: finalGrid,
        gameResult: winnerResult,
        scoreP1: newScoreP1,
        scoreP2: newScoreP2,
        currentStreak: newStreak,
        isBotThinking: false,
      ),
    );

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
        final currentRecordStr = bestScores[GameType.connect4] ?? '';
        int currentRecordStreak = 0;
        final match = RegExp(r'\d+').firstMatch(currentRecordStr);
        if (match != null) {
          currentRecordStreak = int.tryParse(match.group(0)!) ?? 0;
        }

        if (currentStreak > currentRecordStreak) {
          bestScores[GameType.connect4] =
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
