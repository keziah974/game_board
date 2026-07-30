import 'package:equatable/equatable.dart';

import '../../domain/entities/user_stats_entity.dart';

abstract class ProfileStatsState extends Equatable {
  const ProfileStatsState();

  @override
  List<Object?> get props => [];
}

class ProfileStatsInitial extends ProfileStatsState {
  const ProfileStatsInitial();
}

class ProfileStatsLoading extends ProfileStatsState {
  const ProfileStatsLoading();
}

class ProfileStatsLoaded extends ProfileStatsState {
  final UserStatsEntity stats;

  const ProfileStatsLoaded(this.stats);

  @override
  List<Object?> get props => [stats];
}

class ProfileStatsError extends ProfileStatsState {
  final String message;

  const ProfileStatsError(this.message);

  @override
  List<Object?> get props => [message];
}
