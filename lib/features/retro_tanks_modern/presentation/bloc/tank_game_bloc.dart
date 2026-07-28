import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:retro_arcade_collection/core/utils/sound_manager.dart';
import 'package:retro_arcade_collection/core/utils/vibration_manager.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/game_state.dart' as domain;
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/position.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/direction.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/tank.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/enemy_tank.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/bullet.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/power_up.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/power_up_type.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/tile.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/tile_type.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/repositories/tank_repository.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/repositories/level_repository.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/bloc/tank_game_event.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/bloc/tank_game_state.dart';

class TankGameBloc extends Bloc<TankGameEvent, TankGameState> {
  final TankRepository _repository;
  final LevelRepository _levelRepository;
  final SoundManager _soundManager = SoundManager();
  final VibrationManager _vibrationManager = VibrationManager();
  final Uuid _uuid = const Uuid();
  final Random _random = Random();

  Timer? _gameTimer;

  TankGameBloc({
    required TankRepository repository,
    required LevelRepository levelRepository,
  })  : _repository = repository,
        _levelRepository = levelRepository,
        super(TankGameState(
          gameState: domain.TankGameState.initial(),
        )) {
    on<StartGameEvent>(_onStartGame);
    on<MoveTankEvent>(_onMoveTank);
    on<StopTankEvent>(_onStopTank);
    on<ShootBulletEvent>(_onShootBullet);
    on<GameTickEvent>(_onGameTick);
    on<PauseGameEvent>(_onPauseGame);
    on<ResumeGameEvent>(_onResumeGame);
    on<RestartGameEvent>(_onRestartGame);
    on<NextLevelEvent>(_onNextLevel);
    on<GameOverEvent>(_onGameOver);
  }

  Future<void> _onStartGame(
    StartGameEvent event,
    Emitter<TankGameState> emit,
  ) async {
    _stopGameLoop();

    final bestScore = await _repository.getBestScore();
    final level = await _levelRepository.getLevel(event.levelNumber);

    final playerTank = Tank(
      position: const Position(x: 96, y: 176), // Bottom center spawn
      direction: Direction.up,
      lives: 3,
    );

    emit(TankGameState(
      gameState: domain.TankGameState(
        status: domain.RetroTanksModernStatus.playing,
        currentLevel: level,
        playerTank: playerTank,
        tiles: domain.TankGameState.initializeTiles(level),
        score: 0,
        bestScore: bestScore,
        playerLives: 3,
      ),
    ));

    _startGameLoop();
  }

  void _onMoveTank(
    MoveTankEvent event,
    Emitter<TankGameState> emit,
  ) {
    if (state.gameState.status != domain.RetroTanksModernStatus.playing) return;
    if (state.gameState.playerTank == null) return;

    final newTank = state.gameState.playerTank!.changeDirection(event.direction);
    emit(state.copyWith(
      gameState: state.gameState.copyWith(playerTank: newTank),
    ));
  }

  void _onStopTank(
    StopTankEvent event,
    Emitter<TankGameState> emit,
  ) {

  }

  void _onShootBullet(
    ShootBulletEvent event,
    Emitter<TankGameState> emit,
  ) {
    if (state.gameState.status != domain.RetroTanksModernStatus.playing) return;
    if (state.gameState.playerTank == null) return;

    final playerTank = state.gameState.playerTank!;
    final playerBullets = state.gameState.bullets
        .where((b) => b.isPlayerBullet)
        .length;

    if (playerBullets >= playerTank.maxBullets) return;

    final bullet = Bullet(
      id: _uuid.v4(),
      position: Position(
        x: playerTank.position.x + 8,
        y: playerTank.position.y + 8,
      ),
      direction: playerTank.direction,
      isPlayerBullet: true,
      speed: playerTank.bulletSpeed,
      canDestroySteel: playerTank.canDestroySteel,
    );

    emit(state.copyWith(
      gameState: state.gameState.copyWith(
        bullets: [...state.gameState.bullets, bullet],
      ),
    ));

    _soundManager.playSound('sounds/shoot.mp3');
  }

  void _onGameTick(
    GameTickEvent event,
    Emitter<TankGameState> emit,
  ) {
    if (state.gameState.status != domain.RetroTanksModernStatus.playing) return;

    var newState = state.gameState.copyWith(
      gameTime: state.gameState.gameTime + event.deltaTime,
    );

    if (newState.playerTank != null) {
      final movedTank = newState.playerTank!.move(event.deltaTime);

      final clampedTank = _clampTankPosition(movedTank);
      if (_canTankMoveToPosition(clampedTank.position, newState)) {
        newState = newState.copyWith(playerTank: clampedTank);
      }
    }

    newState = _updateBullets(newState, event.deltaTime);

    if (!newState.enemiesFrozen) {
      newState = _updateEnemies(newState, event.deltaTime);
    }

    newState = _checkCollisions(newState);

    newState = _spawnEnemies(newState, event.deltaTime);

    newState = _updatePowerUps(newState);

    if (newState.isLevelComplete) {
      newState = newState.copyWith(
        status: domain.RetroTanksModernStatus.levelComplete,
      );
      _stopGameLoop();
    }

    if (newState.shouldGameOver) {
      newState = newState.copyWith(
        status: domain.RetroTanksModernStatus.gameOver,
      );
      _stopGameLoop();
      add(const GameOverEvent());
    }

    emit(state.copyWith(gameState: newState));
  }

  domain.TankGameState _updateBullets(
    domain.TankGameState currentState,
    double deltaTime,
  ) {
    final newBullets = currentState.bullets
        .map((bullet) => bullet.move(deltaTime))
        .where((bullet) => !bullet.isOutOfBounds(
              mapWidth: 208,
              mapHeight: 208,
            ))
        .toList();

    return currentState.copyWith(bullets: newBullets);
  }

  domain.TankGameState _updateEnemies(
    domain.TankGameState currentState,
    double deltaTime,
  ) {

    final newEnemies = currentState.enemies.map((enemy) {

      return enemy.move(deltaTime);
    }).toList();

    return currentState.copyWith(enemies: newEnemies);
  }

  domain.TankGameState _checkCollisions(domain.TankGameState currentState) {
    var newState = currentState;
    final newBullets = <Bullet>[];
    final newEnemies = <EnemyTank>[];
    var newScore = currentState.score;
    var newEnemiesKilled = currentState.enemiesKilled;

    for (final bullet in currentState.bullets) {
      bool shouldRemove = false;

      if (bullet.isOutOfBounds(mapWidth: 208, mapHeight: 208)) {
        shouldRemove = true;
        continue;
      }

      final bulletGridX = bullet.position.gridX;
      final bulletGridY = bullet.position.gridY;
      final tilePos = Position(x: bulletGridX.toDouble(), y: bulletGridY.toDouble());
      final tile = currentState.tiles[tilePos];

      if (tile != null && tile.type.blocksBullets) {
        if (bullet.canDestroySteel || tile.type.isDestructible) {

          final damagedTile = tile.takeDamage();
          if (damagedTile.isDestroyed) {
            final newTiles = Map<Position, Tile>.from(currentState.tiles);
            newTiles.remove(tilePos);
            newState = newState.copyWith(tiles: newTiles);
          } else {
            final newTiles = Map<Position, Tile>.from(currentState.tiles);
            newTiles[tilePos] = damagedTile;
            newState = newState.copyWith(tiles: newTiles);
          }
        }
        shouldRemove = true;
        continue;
      }

      if (!bullet.isPlayerBullet && currentState.playerTank != null) {
        if (bullet.boundingBox.overlaps(currentState.playerTank!.boundingBox)) {
          final damagedTank = currentState.playerTank!.takeDamage();
          if (damagedTank.isDead) {
            newState = newState.copyWith(
              playerTank: null,
              playerLives: currentState.playerLives - 1,
            );
          } else {
            newState = newState.copyWith(playerTank: damagedTank);
          }
          shouldRemove = true;
          continue;
        }
      }

      if (bullet.isPlayerBullet) {
        for (final enemy in currentState.enemies) {
          if (bullet.boundingBox.overlaps(enemy.boundingBox)) {
            final damagedEnemy = enemy.takeDamage();
            if (damagedEnemy.isDead) {
              newEnemiesKilled++;
              newScore += enemy.type.points;

              if (enemy.dropsPowerUp) {

              }
            } else {
              newEnemies.add(damagedEnemy);
            }
            shouldRemove = true;
            break;
          }
        }
        if (shouldRemove) continue;
      }

      final basePos = currentState.currentLevel.basePosition;
      final baseRect = Rect.fromLTWH(
        basePos.x * 16,
        basePos.y * 16,
        32,
        32,
      );
      if (bullet.boundingBox.overlaps(baseRect)) {
        newState = newState.copyWith(isBaseDestroyed: true);
        shouldRemove = true;
        continue;
      }

      if (!shouldRemove) {
        newBullets.add(bullet);
      }
    }

    for (final enemy in currentState.enemies) {
      bool wasHit = false;
      for (final bullet in currentState.bullets) {
        if (bullet.isPlayerBullet && bullet.boundingBox.overlaps(enemy.boundingBox)) {
          wasHit = true;
          break;
        }
      }
      if (!wasHit && !enemy.isDead) {
        newEnemies.add(enemy);
      }
    }

    return newState.copyWith(
      bullets: newBullets,
      enemies: newEnemies,
      score: newScore,
      enemiesKilled: newEnemiesKilled,
    );
  }

  Tank _clampTankPosition(Tank tank) {
    final clampedX = tank.position.x.clamp(0.0, 192.0); // 208 - 16
    final clampedY = tank.position.y.clamp(0.0, 192.0);
    return tank.copyWith(
      position: Position(x: clampedX, y: clampedY),
    );
  }

  bool _canTankMoveToPosition(Position position, domain.TankGameState gameState) {

    if (position.x < 0 || position.x > 192 || position.y < 0 || position.y > 192) {
      return false;
    }

    final gridX = position.gridX;
    final gridY = position.gridY;
    final tilePos = Position(x: gridX.toDouble(), y: gridY.toDouble());
    final tile = gameState.tiles[tilePos];

    if (tile != null && !tile.type.isPassable) {
      return false;
    }

    return true;
  }

  domain.TankGameState _spawnEnemies(
    domain.TankGameState currentState,
    double deltaTime,
  ) {

    return currentState;
  }

  domain.TankGameState _updatePowerUps(domain.TankGameState currentState) {
    final now = currentState.gameTime;
    final expiredPowerUps = currentState.powerUps
        .where((pu) => pu.isExpired(now))
        .map((pu) => pu.id)
        .toList();

    if (expiredPowerUps.isNotEmpty) {
      return currentState.copyWith(
        powerUps: currentState.powerUps
            .where((pu) => !expiredPowerUps.contains(pu.id))
            .toList(),
      );
    }

    return currentState;
  }

  void _onPauseGame(
    PauseGameEvent event,
    Emitter<TankGameState> emit,
  ) {
    _stopGameLoop();
    emit(state.copyWith(
      gameState: state.gameState.copyWith(
        status: domain.RetroTanksModernStatus.paused,
      ),
    ));
  }

  void _onResumeGame(
    ResumeGameEvent event,
    Emitter<TankGameState> emit,
  ) {
    emit(state.copyWith(
      gameState: state.gameState.copyWith(
        status: domain.RetroTanksModernStatus.playing,
      ),
    ));
    _startGameLoop();
  }

  Future<void> _onRestartGame(
    RestartGameEvent event,
    Emitter<TankGameState> emit,
  ) async {
    _stopGameLoop();
    add(StartGameEvent(levelNumber: state.gameState.currentLevel.levelNumber));
  }

  Future<void> _onNextLevel(
    NextLevelEvent event,
    Emitter<TankGameState> emit,
  ) async {
    final nextLevel = state.gameState.currentLevel.levelNumber + 1;
    add(StartGameEvent(levelNumber: nextLevel));
  }

  Future<void> _onGameOver(
    GameOverEvent event,
    Emitter<TankGameState> emit,
  ) async {
    final finalScore = state.gameState.score;
    final bestScore = await _repository.getBestScore();

    if (finalScore > bestScore) {
      await _repository.saveBestScore(finalScore);
      await _repository.submitScore(
        score: finalScore,
        level: state.gameState.currentLevel.levelNumber,
        enemiesKilled: state.gameState.enemiesKilled,
      );
    }

    emit(state.copyWith(
      gameState: state.gameState.copyWith(
        bestScore: finalScore > bestScore ? finalScore : bestScore,
      ),
    ));
  }

  void _startGameLoop() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(
      const Duration(milliseconds: 16), // ~60 FPS
      (_) {
        if (state.gameState.status == domain.RetroTanksModernStatus.playing) {
          add(const GameTickEvent(0.016));
        }
      },
    );
  }

  void _stopGameLoop() {
    _gameTimer?.cancel();
    _gameTimer = null;
  }

  @override
  Future<void> close() {
    _stopGameLoop();
    return super.close();
  }
}

