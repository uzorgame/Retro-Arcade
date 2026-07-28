import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:retro_arcade_collection/features/leaderboard/domain/repositories/leaderboard_repository.dart';
import 'package:retro_arcade_collection/features/leaderboard/presentation/bloc/leaderboard_event.dart';
import 'package:retro_arcade_collection/features/leaderboard/presentation/bloc/leaderboard_state.dart';

class LeaderboardBloc extends Bloc<LeaderboardEvent, LeaderboardState> {
  final LeaderboardRepository _repository;

  LeaderboardBloc({required LeaderboardRepository repository})
      : _repository = repository,
        super(const LeaderboardState()) {
    on<LoadLeaderboardEvent>(_onLoadLeaderboard);
    on<SubmitScoreEvent>(_onSubmitScore);
  }

  Future<void> _onLoadLeaderboard(
    LoadLeaderboardEvent event,
    Emitter<LeaderboardState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      await emit.forEach(
        _repository.getTopScores(limit: 100),
        onData: (scores) {
          return state.copyWith(
            scores: scores,
            isLoading: false,
          );
        },
        onError: (error, stackTrace) {
          return state.copyWith(
            isLoading: false,
            errorMessage: 'Failed to load leaderboard: $error',
          );
        },
      );
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load leaderboard: $e',
      ));
    }
  }

  Future<void> _onSubmitScore(
    SubmitScoreEvent event,
    Emitter<LeaderboardState> emit,
  ) async {
    try {
      await _repository.submitScore(event.scoreEntry);
      add(const LoadLeaderboardEvent());
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to submit score: $e',
      ));
    }
  }
}



