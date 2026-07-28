import 'package:equatable/equatable.dart';
import 'package:retro_arcade_collection/features/leaderboard/domain/entities/score_entry.dart';

abstract class LeaderboardEvent extends Equatable {
  const LeaderboardEvent();

  @override
  List<Object?> get props => [];
}

class LoadLeaderboardEvent extends LeaderboardEvent {
  const LoadLeaderboardEvent();
}

class SubmitScoreEvent extends LeaderboardEvent {
  final ScoreEntry scoreEntry;

  const SubmitScoreEvent(this.scoreEntry);

  @override
  List<Object?> get props => [scoreEntry];
}



