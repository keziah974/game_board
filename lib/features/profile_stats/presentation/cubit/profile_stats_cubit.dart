import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/profile_stats_repository.dart';
import '../../domain/usecases/get_user_stats_usecase.dart';
import 'profile_stats_state.dart';

class ProfileStatsCubit extends Cubit<ProfileStatsState> {
  final GetUserStatsUseCase getUserStatsUseCase;
  final ProfileStatsRepository repository;
  StreamSubscription? _statsSubscription;

  ProfileStatsCubit({
    required this.getUserStatsUseCase,
    required this.repository,
  }) : super(const ProfileStatsInitial());

  void loadStats(String userId) async {
    emit(const ProfileStatsLoading());
    try {
      final initialStats = await getUserStatsUseCase(userId);
      emit(ProfileStatsLoaded(initialStats));
    } catch (e) {
      emit(ProfileStatsError(e.toString()));
    }

    _statsSubscription?.cancel();
    _statsSubscription = repository.watchUserStats(userId).listen((stats) {
      emit(ProfileStatsLoaded(stats));
    });
  }

  @override
  Future<void> close() {
    _statsSubscription?.cancel();
    return super.close();
  }
}
