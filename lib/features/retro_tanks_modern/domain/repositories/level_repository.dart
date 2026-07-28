import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/level.dart';

abstract class LevelRepository {
  Future<Level> getLevel(int levelNumber);
  Future<List<Level>> getAllLevels();
  Future<int> getUnlockedLevels();
  Future<void> unlockLevel(int levelNumber);
}



