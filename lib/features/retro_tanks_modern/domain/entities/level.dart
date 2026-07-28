import 'dart:math';
import 'package:equatable/equatable.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/position.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/tile_type.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/enemy_type.dart';

class Level extends Equatable {
  final int levelNumber;
  final String name;
  final List<List<TileType>> mapData; // 13x13 grid
  final List<EnemyType> enemyWave; // 20 enemies
  final int totalEnemies;
  final Position basePosition;

  const Level({
    required this.levelNumber,
    required this.name,
    required this.mapData,
    required this.enemyWave,
    this.totalEnemies = 20,
    this.basePosition = const Position(x: 6, y: 11), // Grid position
  });

  Position gridToPixel(int gridX, int gridY) {
    return Position(x: gridX * 16.0, y: gridY * 16.0);
  }

  TileType getTile(int x, int y) {
    if (x < 0 || x >= 13 || y < 0 || y >= 13) {
      return TileType.steel; // Out of bounds = wall
    }
    return mapData[y][x];
  }

  factory Level.level1() {
    return Level(
      levelNumber: 1,
      name: 'Level 1',
      mapData: _createLevel1Map(),
      enemyWave: _createLevel1Enemies(),
    );
  }

  static List<List<TileType>> _createLevel1Map() {

    return List.generate(13, (y) {
      return List.generate(13, (x) {

        if (x == 0 || x == 12 || y == 0 || y == 12) {
          return TileType.brick;
        }

        if (y >= 10 && x >= 5 && x <= 7) {
          if (y == 10 || x == 5 || x == 7) {
            return TileType.brick;
          }
          if (y == 11 && (x == 6 || x == 7)) {
            return TileType.base;
          }
        }

        if ((x == 3 || x == 9) && y >= 3 && y <= 6) {
          return TileType.brick;
        }

        if ((x == 6 || x == 7) && (y == 3 || y == 4)) {
          return TileType.water;
        }

        if ((x == 2 || x == 10) && y >= 5 && y <= 8) {
          return TileType.forest;
        }

        return TileType.empty;
      });
    });
  }

  static List<EnemyType> _createLevel1Enemies() {

    List<EnemyType> enemies = [];

    enemies.addAll(List.filled(10, EnemyType.basic));

    enemies.addAll(List.filled(5, EnemyType.fast));

    enemies.addAll(List.filled(3, EnemyType.power));

    enemies.addAll(List.filled(2, EnemyType.armor));

    enemies.shuffle(Random());

    return enemies;
  }

  @override
  List<Object?> get props => [
        levelNumber,
        name,
        mapData,
        enemyWave,
        totalEnemies,
        basePosition,
      ];
}



