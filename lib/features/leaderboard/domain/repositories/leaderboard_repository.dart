import 'package:retro_arcade_collection/features/leaderboard/domain/entities/score_entry.dart';

abstract class LeaderboardRepository {
  Future<void> submitScore(ScoreEntry scoreEntry);
  Stream<List<ScoreEntry>> getTopScores({int limit = 100});
  Future<int?> getPlayerRank(String deviceId);
}



