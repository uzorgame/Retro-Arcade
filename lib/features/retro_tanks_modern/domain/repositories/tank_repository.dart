abstract class TankRepository {
  Future<int> getBestScore();
  Future<void> saveBestScore(int score);
  Future<void> submitScore({
    required int score,
    required int level,
    required int enemiesKilled,
  });
}



