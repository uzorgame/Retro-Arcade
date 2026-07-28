import 'package:equatable/equatable.dart';
import 'package:retro_arcade_collection/features/leaderboard/domain/entities/score_entry.dart';

class LeaderboardState extends Equatable {
  final List<ScoreEntry> scores;
  final bool isLoading;
  final String? errorMessage;

  const LeaderboardState({
    this.scores = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  LeaderboardState copyWith({
    List<ScoreEntry>? scores,
    bool? isLoading,
    String? errorMessage,
  }) {
    return LeaderboardState(
      scores: scores ?? this.scores,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [scores, isLoading, errorMessage];
}



