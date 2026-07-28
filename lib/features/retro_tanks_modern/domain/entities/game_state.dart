import 'package:equatable/equatable.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/position.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/tile.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/tile_type.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/level.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/tank.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/enemy_tank.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/bullet.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/power_up.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/power_up_type.dart';

enum RetroTanksModernStatus {
  initial,
  playing,
  paused,
  levelComplete,
  gameOver,
}

class TankGameState extends Equatable {
  final RetroTanksModernStatus status;
  final Level currentLevel;
  final Tank? playerTank;
  final List<EnemyTank> enemies;
  final List<Bullet> bullets;
  final List<PowerUp> powerUps;
  final Map<Position, Tile> tiles; // Dynamic tiles (destructible)
  final bool isBaseDestroyed;
  final int score;
  final int enemiesKilled;
  final int enemiesRemaining;
  final double gameTime; // For timing logic
  final Map<PowerUpType, double> activePowerUps; // Type → expiration time
  final bool enemiesFrozen;
  final int playerLives;
  final int bestScore;

  TankGameState({
    required this.status,
    required this.currentLevel,
    this.playerTank,
    this.enemies = const [],
    this.bullets = const [],
    this.powerUps = const [],
    required this.tiles,
    this.isBaseDestroyed = false,
    required this.score,
    this.enemiesKilled = 0,
    int? enemiesRemaining,
    this.gameTime = 0,
    this.activePowerUps = const {},
    this.enemiesFrozen = false,
    this.playerLives = 3,
    required this.bestScore,
  }) : enemiesRemaining = enemiesRemaining ?? currentLevel.totalEnemies;

  factory TankGameState.initial() {
    final level = Level.level1();
    return TankGameState(
      status: RetroTanksModernStatus.initial,
      currentLevel: level,
      tiles: TankGameState.initializeTiles(level),
      score: 0,
      bestScore: 0,
    );
  }

  static Map<Position, Tile> initializeTiles(Level level) {
    final Map<Position, Tile> tiles = {};

    for (int y = 0; y < 13; y++) {
      for (int x = 0; x < 13; x++) {
        final tileType = level.getTile(x, y);
        if (tileType != TileType.empty) {
          tiles[Position(x: x.toDouble(), y: y.toDouble())] = Tile(
            gridPosition: Position(x: x.toDouble(), y: y.toDouble()),
            type: tileType,
          );
        }
      }
    }

    return tiles;
  }

  bool get isLevelComplete {
    return enemiesKilled >= currentLevel.totalEnemies && enemies.isEmpty;
  }

  bool get shouldGameOver {
    return isBaseDestroyed || (playerTank != null && playerTank!.isDead);
  }

  int get activeEnemyCount => enemies.length;

  int get playerBulletCount {
    return bullets.where((b) => b.isPlayerBullet).length;
  }

  @override
  List<Object?> get props => [
        status,
        currentLevel,
        playerTank,
        enemies,
        bullets,
        powerUps,
        tiles,
        isBaseDestroyed,
        score,
        enemiesKilled,
        enemiesRemaining,
        gameTime,
        activePowerUps,
        enemiesFrozen,
        playerLives,
        bestScore,
      ];

  TankGameState copyWith({
    RetroTanksModernStatus? status,
    Level? currentLevel,
    Tank? playerTank,
    List<EnemyTank>? enemies,
    List<Bullet>? bullets,
    List<PowerUp>? powerUps,
    Map<Position, Tile>? tiles,
    bool? isBaseDestroyed,
    int? score,
    int? enemiesKilled,
    int? enemiesRemaining,
    double? gameTime,
    Map<PowerUpType, double>? activePowerUps,
    bool? enemiesFrozen,
    int? playerLives,
    int? bestScore,
  }) {
    return TankGameState(
      status: status ?? this.status,
      currentLevel: currentLevel ?? this.currentLevel,
      playerTank: playerTank ?? this.playerTank,
      enemies: enemies ?? this.enemies,
      bullets: bullets ?? this.bullets,
      powerUps: powerUps ?? this.powerUps,
      tiles: tiles ?? this.tiles,
      isBaseDestroyed: isBaseDestroyed ?? this.isBaseDestroyed,
      score: score ?? this.score,
      enemiesKilled: enemiesKilled ?? this.enemiesKilled,
      enemiesRemaining: enemiesRemaining ?? this.enemiesRemaining,
      gameTime: gameTime ?? this.gameTime,
      activePowerUps: activePowerUps ?? this.activePowerUps,
      enemiesFrozen: enemiesFrozen ?? this.enemiesFrozen,
      playerLives: playerLives ?? this.playerLives,
      bestScore: bestScore ?? this.bestScore,
    );
  }
}

