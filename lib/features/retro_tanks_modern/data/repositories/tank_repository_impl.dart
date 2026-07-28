import 'package:uuid/uuid.dart';
import 'package:retro_arcade_collection/core/utils/device_helper.dart';
import 'package:retro_arcade_collection/core/utils/storage_manager.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/repositories/tank_repository.dart';
import 'package:retro_arcade_collection/features/leaderboard/domain/repositories/leaderboard_repository.dart';
import 'package:retro_arcade_collection/features/leaderboard/domain/entities/score_entry.dart';

class TankRepositoryImpl implements TankRepository {
  static const String _bestScoreKey = 'retro_tanks_modern_best_score';
  final LeaderboardRepository _leaderboardRepository;
  final StorageManager _storageManager;
  final Uuid _uuid = const Uuid();

  TankRepositoryImpl({
    required LeaderboardRepository leaderboardRepository,
    required StorageManager storageManager,
  })  : _leaderboardRepository = leaderboardRepository,
        _storageManager = storageManager;

  @override
  Future<int> getBestScore() async {
    return await _storageManager.getBestScore(_bestScoreKey);
  }

  @override
  Future<void> saveBestScore(int score) async {
    await _storageManager.saveBestScore(_bestScoreKey, score);
  }

  @override
  Future<void> submitScore({
    required int score,
    required int level,
    required int enemiesKilled,
  }) async {
    try {
      final deviceId = await DeviceHelper.getDeviceId();
      final scoreEntry = ScoreEntry(
        userId: _uuid.v4(),
        playerName: 'Player',
        score: score,
        timestamp: DateTime.now(),
        deviceId: deviceId,
      );
      await _leaderboardRepository.submitScore(scoreEntry);
    } catch (e) {

      print('Failed to submit tank battle score: $e');
    }
  }
}

