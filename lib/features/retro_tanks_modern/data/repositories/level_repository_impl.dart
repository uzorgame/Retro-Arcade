import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/level.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/repositories/level_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LevelRepositoryImpl implements LevelRepository {
  static const String _unlockedLevelsKey = 'retro_tanks_modern_unlocked_levels';

  @override
  Future<Level> getLevel(int levelNumber) async {

    if (levelNumber == 1) {
      return Level.level1();
    }

    return Level.level1();
  }

  @override
  Future<List<Level>> getAllLevels() async {

    return [Level.level1()];
  }

  @override
  Future<int> getUnlockedLevels() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_unlockedLevelsKey) ?? 1; // Level 1 unlocked by default
  }

  @override
  Future<void> unlockLevel(int levelNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final currentUnlocked = await getUnlockedLevels();
    if (levelNumber > currentUnlocked) {
      await prefs.setInt(_unlockedLevelsKey, levelNumber);
    }
  }
}



