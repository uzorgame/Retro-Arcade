
class ScoreCalculator {

  static String formatScore(int score) {
    if (score < 1000) return score.toString();
    
    final String scoreStr = score.toString();
    final StringBuffer buffer = StringBuffer();
    
    int count = 0;
    for (int i = scoreStr.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(scoreStr[i]);
      count++;
    }
    
    return buffer.toString().split('').reversed.join();
  }

  static double calculateIncrease(int oldScore, int newScore) {
    if (oldScore == 0) return newScore > 0 ? 100.0 : 0.0;
    return ((newScore - oldScore) / oldScore) * 100;
  }

  static bool isNewRecord(int currentScore, int previousBest) {
    return currentScore > previousBest;
  }

  static int calculateRank(int score, List<int> sortedScores) {
    if (sortedScores.isEmpty) return 1;
    
    for (int i = 0; i < sortedScores.length; i++) {
      if (score >= sortedScores[i]) {
        return i + 1;
      }
    }
    
    return sortedScores.length + 1;
  }

  static int calculateComboMultiplier(int comboCount) {
    if (comboCount <= 1) return 1;
    if (comboCount <= 3) return comboCount;
    if (comboCount <= 5) return comboCount * 2;
    return comboCount * 3;
  }
}



