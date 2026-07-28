import 'package:retro_arcade_collection/features/leaderboard/domain/entities/score_entry.dart';
import 'package:retro_arcade_collection/features/leaderboard/domain/repositories/leaderboard_repository.dart';
import 'package:retro_arcade_collection/features/leaderboard/data/models/score_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LeaderboardRepositoryImpl implements LeaderboardRepository {
  static const String _localScoresKey = 'local_leaderboard_scores';

  LeaderboardRepositoryImpl();

  Future<List<ScoreEntry>> _getLocalScores() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final scoresJson = prefs.getStringList(_localScoresKey) ?? [];
      return scoresJson
          .map((json) => ScoreModel.fromJson(json))
          .toList()
        ..sort((a, b) => b.score.compareTo(a.score));
    } catch (e) {
      return [];
    }
  }

  Future<void> _saveLocalScore(ScoreEntry scoreEntry) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final scores = await _getLocalScores();
      scores.add(scoreEntry);
      scores.sort((a, b) => b.score.compareTo(a.score));

      final topScores = scores.take(100).toList();
      final scoresJson = topScores.map((s) => ScoreModel.fromScoreEntry(s).toJson()).toList();
      await prefs.setStringList(_localScoresKey, scoresJson);
    } catch (e) {

    }
  }

  @override
  Future<void> submitScore(ScoreEntry scoreEntry) async {

    await _saveLocalScore(scoreEntry);
  }

  @override
  Stream<List<ScoreEntry>> getTopScores({int limit = 100}) async* {

    final localScores = await _getLocalScores();
    yield localScores.take(limit).toList();
  }

  @override
  Future<int?> getPlayerRank(String deviceId) async {
    try {
      final scores = await _getLocalScores();

      for (int i = 0; i < scores.length; i++) {
        if (scores[i].deviceId == deviceId) {
          return i + 1; // Rank is 1-based
        }
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }
}

