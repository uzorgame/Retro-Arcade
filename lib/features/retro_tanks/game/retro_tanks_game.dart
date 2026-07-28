import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'game_state.dart';
import 'components/player_tank.dart';
import 'components/enemy_tank.dart';
import 'components/bullet.dart';
import 'components/brick.dart';
import 'components/base_eagle.dart';
import 'components/bonus.dart';
import 'components/explosion.dart';
import 'level_loader.dart';
import 'audio_manager.dart';

class RetroTanksGame extends FlameGame with HasCollisionDetection {
  final VoidCallback onGameOver;
  final VoidCallback onLevelComplete;

  final GlobalGameState gameState = GlobalGameState();
  final LevelLoader levelLoader = LevelLoader();
  final RetroTanksAudioManager audioManager = RetroTanksAudioManager();

  PlayerTank? player1;
  PlayerTank? player2;
  BaseEagle? baseEagle;

  final List<EnemyTank> enemies = [];
  final List<Bullet> bullets = [];
  final List<Brick> bricks = [];
  final List<BonusItem> bonuses = [];

  final ValueNotifier<int> remainingEnemies = ValueNotifier<int>(GameConstants.initialEnemyCount);
  int maxEnemiesOnScreen = 4;
  double enemySpawnTimer = 0;
  double enemySpawnDelay = 3.0;

  bool _isPaused = false;
  bool _isGameStarted = false;
  bool _baseDestroyed = false;

  double? freezeTimer;
  double? shovelTimer;

  RetroTanksGame({
    required this.onGameOver,
    required this.onLevelComplete,
  });

  bool get isPaused => _isPaused;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    images.prefix = 'assets/';

    await audioManager.init();

    camera.viewfinder.anchor = Anchor.topLeft;

    add(RectangleComponent(
      size: Vector2(GameConstants.mapPixelWidth, GameConstants.mapPixelHeight),
      paint: Paint()..color = Colors.black,
    ));
  }

  Future<void> startGame(GameMode mode) async {
    gameState.mode = mode;
    gameState.state = GameState.playing;
    _isGameStarted = true;
    _isPaused = false;
    _baseDestroyed = false;

    audioManager.playStageStart();

    await loadLevel(gameState.currentLevel);
    
    print('Level loaded: ${bricks.length} bricks, base: $baseEagle, player: $player1');
  }

  Future<void> loadLevel(int levelNum) async {
    print('Loading level $levelNum...');

    clearLevel();
    
    gameState.currentLevel = levelNum;
    remainingEnemies.value = GameConstants.initialEnemyCount;
    enemySpawnTimer = 0;
    _baseDestroyed = false;
    _isGameStarted = true;
    gameState.state = GameState.playing;

    final levelData = await levelLoader.loadLevel(levelNum);
    print('Level data loaded: ${levelData.length} blocks');

    for (final blockData in levelData) {
      final brick = Brick(
        gridPosition: Vector2(blockData['x'].toDouble(), blockData['y'].toDouble()),
        type: BrickType.values[blockData['type'] as int],
      );
      bricks.add(brick);
      add(brick);
    }
    print('Bricks created: ${bricks.length}');

    baseEagle = BaseEagle(
      position: Vector2(
        GameConstants.baseX * GameConstants.cellSize.toDouble() + GameConstants.cellSize,
        GameConstants.baseY * GameConstants.cellSize.toDouble() + GameConstants.cellSize,
      ),
    );
    add(baseEagle!);

    _createBaseBricks();

    _spawnPlayer1();

    _spawnEnemy();
  }

  void _createBaseBricks() {
    for (final pos in GameConstants.baseBrickPositions) {

      final existingBrick = bricks.where((b) => 
        b.gridX == pos[0] && b.gridY == pos[1]
      ).firstOrNull;
      
      if (existingBrick == null) {
        final brick = Brick(
          gridPosition: Vector2(pos[0].toDouble(), pos[1].toDouble()),
          type: BrickType.wall,
        );
        bricks.add(brick);
        add(brick);
      }
    }
  }

  void _spawnPlayer1() {
    player1 = PlayerTank(
      playerId: PlayerId.p1,
      position: Vector2(
        9 * GameConstants.cellSize.toDouble(),
        25 * GameConstants.cellSize.toDouble(),
      ),
      game: this,
    );
    add(player1!);
  }

  void _spawnPlayer2() {
    player2 = PlayerTank(
      playerId: PlayerId.p2,
      position: Vector2(
        17 * GameConstants.cellSize.toDouble(),
        25 * GameConstants.cellSize.toDouble(),
      ),
      game: this,
    );
    add(player2!);
  }

  void _spawnEnemy() {
    if (remainingEnemies.value <= 0 || enemies.length >= maxEnemiesOnScreen) return;

    final spawnIndex = DateTime.now().millisecondsSinceEpoch % 3;
    final spawnPos = GameConstants.enemySpawnPositions[spawnIndex];

    final enemyType = _selectEnemyType();
    
    final enemy = EnemyTank(
      position: Vector2(
        spawnPos[0] * GameConstants.cellSize.toDouble() + GameConstants.tankSize / 2,
        spawnPos[1] * GameConstants.cellSize.toDouble() + GameConstants.tankSize / 2,
      ),
      type: enemyType,
      game: this,
    );
    
    enemies.add(enemy);
    add(enemy);
  }

  EnemyType _selectEnemyType() {

    final totalSpawned = GameConstants.initialEnemyCount - remainingEnemies.value;
    final random = DateTime.now().millisecondsSinceEpoch % 100;

    if (totalSpawned < 5) {
      if (random < 70) return EnemyType.typeA;
      if (random < 90) return EnemyType.typeB;
      return EnemyType.typeC;
    } else if (totalSpawned < 12) {
      if (random < 40) return EnemyType.typeA;
      if (random < 70) return EnemyType.typeB;
      if (random < 90) return EnemyType.typeC;
      return EnemyType.typeD;
    } else {
      if (random < 20) return EnemyType.typeA;
      if (random < 45) return EnemyType.typeB;
      if (random < 75) return EnemyType.typeC;
      return EnemyType.typeD;
    }
  }

  void clearLevel() {

    audioManager.stopAll();

    for (final enemy in enemies) {
      enemy.removeFromParent();
    }
    enemies.clear();

    for (final bullet in bullets) {
      bullet.removeFromParent();
    }
    bullets.clear();

    for (final brick in bricks) {
      brick.removeFromParent();
    }
    bricks.clear();

    for (final bonus in bonuses) {
      bonus.removeFromParent();
    }
    bonuses.clear();

    baseEagle?.removeFromParent();
    baseEagle = null;

    player1?.removeFromParent();
    player1 = null;
    player2?.removeFromParent();
    player2 = null;

    freezeTimer = null;
    shovelTimer = null;
  }

  @override
  void update(double dt) {
    if (!_isGameStarted || _isPaused) return;
    
    super.update(dt);

    enemySpawnTimer += dt;
    if (enemySpawnTimer >= enemySpawnDelay) {
      enemySpawnTimer = 0;
      _spawnEnemy();
    }

    if (freezeTimer != null) {
      freezeTimer = freezeTimer! - dt;
      if (freezeTimer! <= 0) {
        freezeTimer = null;
        _unfreezeEnemies();
      }
    }

    if (shovelTimer != null) {
      shovelTimer = shovelTimer! - dt;
      if (shovelTimer! <= 0) {
        shovelTimer = null;
        _resetBaseBricks();
      }
    }

    if (remainingEnemies.value <= 0 && enemies.isEmpty && !_baseDestroyed) {
      _levelComplete();
    }

    if (_baseDestroyed || _allPlayersDestroyed()) {
      _gameOver();
    }
  }

  bool _allPlayersDestroyed() {
    if (gameState.mode == GameMode.single) {
      return gameState.p1Data.lives <= 0 && (player1 == null || player1!.isDestroyed);
    } else {
      return gameState.p1Data.lives <= 0 && gameState.p2Data.lives <= 0 &&
             (player1 == null || player1!.isDestroyed) &&
             (player2 == null || player2!.isDestroyed);
    }
  }

  void _levelComplete() {
    if (gameState.state == GameState.levelComplete) return;
    
    gameState.state = GameState.levelComplete;
    _isGameStarted = false;

    audioManager.playLevelComplete();
    audioManager.stopAll();
    
    onLevelComplete();
  }

  void _gameOver() {
    if (gameState.state == GameState.gameOver) return;
    
    gameState.state = GameState.gameOver;
    _isGameStarted = false;

    audioManager.playGameOver();
    audioManager.stopAll();
    
    onGameOver();
  }

  void nextLevel() {
    audioManager.playStageStart();
    loadLevel(gameState.currentLevel);
  }

  void togglePause() {
    _isPaused = !_isPaused;
    gameState.state = _isPaused ? GameState.paused : GameState.playing;

    audioManager.playPause();
    
    if (_isPaused) {
      audioManager.stopAll();
    }
  }

  void setPlayerDirection(Direction direction) {
    player1?.setDirection(direction);
  }

  void stopPlayer() {
    player1?.stop();
  }

  void playerFire() {
    player1?.fire();
  }

  void addBullet(Bullet bullet) {
    bullets.add(bullet);
    add(bullet);
  }

  void removeBullet(Bullet bullet) {
    bullets.remove(bullet);
    bullet.removeFromParent();
  }

  void destroyEnemy(EnemyTank enemy, PlayerId? killedBy) {
    enemies.remove(enemy);
    enemy.removeFromParent();

    remainingEnemies.value = (remainingEnemies.value - 1).clamp(0, GameConstants.initialEnemyCount);

    if (killedBy != null) {
      final playerData = killedBy == PlayerId.p1 ? gameState.p1Data : gameState.p2Data;
      playerData.killCount[enemy.type] = (playerData.killCount[enemy.type] ?? 0) + 1;

      int points = 100;
      switch (enemy.type) {
        case EnemyType.typeA:
          points = 100;
          break;
        case EnemyType.typeB:
          points = 200;
          break;
        case EnemyType.typeC:
          points = 300;
          break;
        case EnemyType.typeD:
          points = 400;
          break;
      }
      playerData.score += points;
    }

    if (enemy.hasItem) {
      spawnBonus();
    }

    audioManager.playTankDestroy();
  }

  void destroyPlayer(PlayerTank player) {
    final playerData = player.playerId == PlayerId.p1 
        ? gameState.p1Data 
        : gameState.p2Data;
    
    playerData.lives--;
    
    if (playerData.lives > 0) {

      Future.delayed(const Duration(seconds: 2), () {
        if (_isGameStarted && !_baseDestroyed && gameState.state == GameState.playing) {
          if (player.playerId == PlayerId.p1) {
            _spawnPlayer1();
          } else {
            _spawnPlayer2();
          }
        }
      });
    }
    
    player.removeFromParent();
    if (player.playerId == PlayerId.p1) {
      player1 = null;
    } else {
      player2 = null;
    }
  }

  void destroyBase() {
    _baseDestroyed = true;
    baseEagle?.destroy();

    if (baseEagle != null) {
      add(TankExplosion(position: baseEagle!.position.clone()));
    }
    
    audioManager.playExplosion(big: true);
  }

  void removeBrick(Brick brick) {
    bricks.remove(brick);
    brick.removeFromParent();
  }

  void spawnBonus() {

    double x, y;
    do {
      x = (DateTime.now().millisecondsSinceEpoch % 24 + 1) * GameConstants.cellSize.toDouble();
      y = (DateTime.now().microsecondsSinceEpoch % 24 + 1) * GameConstants.cellSize.toDouble();
    } while (_isNearBase(x, y) || _isNearPlayer(x, y));

    final bonusTypes = BonusType.values;
    final bonusType = bonusTypes[DateTime.now().millisecondsSinceEpoch % bonusTypes.length];
    
    final bonus = BonusItem(
      position: Vector2(x, y),
      type: bonusType,
      game: this,
    );
    
    bonuses.add(bonus);
    add(bonus);

    audioManager.playBonusAppear();
  }

  bool _isNearBase(double x, double y) {
    final baseX = GameConstants.baseX * GameConstants.cellSize;
    final baseY = GameConstants.baseY * GameConstants.cellSize;
    return (x - baseX).abs() < 48 && (y - baseY).abs() < 48;
  }

  bool _isNearPlayer(double x, double y) {
    if (player1 != null) {
      if ((x - player1!.position.x).abs() < 32 && (y - player1!.position.y).abs() < 32) {
        return true;
      }
    }
    if (player2 != null) {
      if ((x - player2!.position.x).abs() < 32 && (y - player2!.position.y).abs() < 32) {
        return true;
      }
    }
    return false;
  }

  void applyBonus(BonusType type, PlayerId playerId) {
    final player = playerId == PlayerId.p1 ? player1 : player2;
    final playerData = playerId == PlayerId.p1 ? gameState.p1Data : gameState.p2Data;

    audioManager.playBonusPick();
    
    switch (type) {
      case BonusType.grenade:

        for (final enemy in List.from(enemies)) {
          add(TankExplosion(position: enemy.position.clone()));
          destroyEnemy(enemy, playerId);
        }
        audioManager.playExplosion(big: true);
        break;
        
      case BonusType.helmet:

        player?.startInvincibility(10.0);
        break;
        
      case BonusType.clock:

        freezeTimer = 10.0;
        _freezeEnemies();
        break;
        
      case BonusType.shovel:

        shovelTimer = 15.0;
        _reinforceBaseBricks();
        break;
        
      case BonusType.tank:

        playerData.lives++;
        audioManager.playExtraLife();
        break;
        
      case BonusType.star:

        player?.upgrade();
        break;
        
      case BonusType.gun:

        player?.upgradeToMax();
        break;
        
      case BonusType.boat:

        player?.setShip(true);
        break;
    }
  }

  void _freezeEnemies() {
    for (final enemy in enemies) {
      enemy.setFreeze(true);
    }
  }

  void _unfreezeEnemies() {
    for (final enemy in enemies) {
      enemy.setFreeze(false);
    }
  }

  void _reinforceBaseBricks() {
    for (final pos in GameConstants.baseBrickPositions) {
      final brick = bricks.where((b) => b.gridX == pos[0] && b.gridY == pos[1]).firstOrNull;
      if (brick != null) {
        brick.changeType(BrickType.stone);
      }
    }
  }

  void _resetBaseBricks() {
    for (final pos in GameConstants.baseBrickPositions) {
      final brick = bricks.where((b) => b.gridX == pos[0] && b.gridY == pos[1]).firstOrNull;
      if (brick != null) {
        brick.changeType(BrickType.wall);
      }
    }
  }

  void removeBonus(BonusItem bonus) {
    bonuses.remove(bonus);
    bonus.removeFromParent();
  }

  Brick? getBrickAt(int x, int y) {
    return bricks.where((b) => b.gridX == x && b.gridY == y).firstOrNull;
  }

  @override
  Color backgroundColor() => Colors.black;
}
