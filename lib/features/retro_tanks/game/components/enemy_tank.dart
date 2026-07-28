import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import '../game_state.dart';
import '../retro_tanks_game.dart';
import 'tank_base.dart';
import 'bullet.dart';
import 'brick.dart';
import 'player_tank.dart';
import 'explosion.dart';
import 'score_popup.dart';

class EnemyTank extends TankBase {
  final EnemyType type;
  final RetroTanksGame game;
  
  bool hasItem = false;
  int _initialArmour = 0;
  
  double _moveTimer = 0;
  double _keepMoveTime = 0;
  double _fireTimer = 0;
  double _fireDelay = 2.0;
  
  final Random _random = Random();

  SpawnEffect? _spawnEffect;
  bool _isSpawning = true;

  EnemyTank({
    required Vector2 position,
    required this.type,
    required this.game,
  }) : super(
    position: position,
    bodyColor: _getColorForType(type),
    trackColor: _getTrackColorForType(type),
  ) {
    _initializeByType();
  }

  static Color _getColorForType(EnemyType type) {
    switch (type) {
      case EnemyType.typeA:
        return const Color(0xFFC0C0C0); // Silver
      case EnemyType.typeB:
        return const Color(0xFF00D0D0); // Aqua
      case EnemyType.typeC:
        return const Color(0xFF00A000); // Green
      case EnemyType.typeD:
        return const Color(0xFFD08000); // Orange/Main
    }
  }

  static Color _getTrackColorForType(EnemyType type) {
    switch (type) {
      case EnemyType.typeA:
        return const Color(0xFF606060);
      case EnemyType.typeB:
        return const Color(0xFF006060);
      case EnemyType.typeC:
        return const Color(0xFF005000);
      case EnemyType.typeD:
        return const Color(0xFF604000);
    }
  }

  void _initializeByType() {
    switch (type) {
      case EnemyType.typeA:

        armour = 0;
        speed = GameConstants.enemySpeedNormal;
        break;
      case EnemyType.typeB:

        armour = 0;
        speed = GameConstants.enemySpeedFast;
        break;
      case EnemyType.typeC:

        armour = 0;
        bulletPower = BulletPower.fast;
        speed = GameConstants.enemySpeedNormal;
        break;
      case EnemyType.typeD:

        armour = 3; // Нужно 4 попадания
        speed = GameConstants.enemySpeedNormal - 20;
        break;
    }
    
    _initialArmour = armour;

    if (_random.nextInt(10) >= 7) {
      hasItem = true;
    }
    
    _keepMoveTime = _random.nextInt(300) + 80;
    direction = Direction.down;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _loadSprites();
    state = TankState.idle;

    _spawnEffect = SpawnEffect(
      position: Vector2(size.x / 2, size.y / 2),
      onComplete: () {
        _spawnEffect = null;
        _isSpawning = false;
        state = TankState.start;
      },
    );
    add(_spawnEffect!);
  }

  Future<void> _loadSprites() async {
    try {




      String baseName = _getSpriteBaseName();
      int spriteNum = _getSpriteNumber();
      
      final image1 = await gameRef.images.load('retro_tanks/sprites/$baseName$spriteNum.png');
      sprite1 = Sprite(image1);

      int sprite2Num = spriteNum + 1;
      if (sprite2Num > 8) sprite2Num = 8;
      
      final image2 = await gameRef.images.load('retro_tanks/sprites/$baseName$sprite2Num.png');
      sprite2 = Sprite(image2);
      
      currentSprite = sprite1;
    } catch (e) {
      print('Failed to load enemy sprites: $e');
    }
  }

  String _getSpriteBaseName() {
    switch (type) {
      case EnemyType.typeA:
        return 'tank_silver'; // Серебряный - базовый враг
      case EnemyType.typeB:
        return 'tank_aqua'; // Голубой - быстрый враг
      case EnemyType.typeC:
        return 'tank_green'; // Зелёный - мощная пушка
      case EnemyType.typeD:
        return 'tank_main'; // Оранжевый - бронированный
    }
  }

  int _getSpriteNumber() {

    if (type == EnemyType.typeD) {

      return 1 + (3 - armour) * 2;
    }
    return 1; // Для остальных всегда первый спрайт
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_isSpawning) return;
    
    if (isFreeze || state != TankState.start) return;

    _checkIceCollision();
    
    _updateAI(dt);
    
    if (!_willCollide(dt)) {
      move(dt);
    } else {
      _keepMoveTime -= 25;
    }
  }
  
  void _checkIceCollision() {
    isOnIce = false;
    for (final brick in game.bricks) {
      if (brick.type == BrickType.ice) {
        if (_checkCollisionWithBrick(position, brick)) {
          isOnIce = true;
          return;
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {

    if (_isSpawning && _spawnEffect != null) {
      return;
    }

    if (hasItem) {
      final time = DateTime.now().millisecondsSinceEpoch / 200;
      if (time.toInt() % 2 == 0) {
        bodyColor = Colors.red;
      } else {
        bodyColor = _getColorForType(type);
      }
    }
    
    super.render(canvas);
  }

  void _updateAI(double dt) {
    _moveTimer += dt * 60;
    _fireTimer += dt * 60;
    
    if (_moveTimer > _keepMoveTime) {
      _moveTimer = 0;
      _keepMoveTime = _random.nextInt(300) + 60;
      
      final p = _random.nextDouble();
      double targetChance = type == EnemyType.typeD ? 0.1 : (type == EnemyType.typeA ? 0.3 : 0.5);
      
      if (p > targetChance) {
        _targetBase(p);
      } else {
        _randomDirection();
      }
    }
    
    if (_fireTimer > _fireDelay * 60) {
      _fireTimer = 0;
      _fireDelay = _random.nextInt(100) / 60 + 0.67;
      fire();
    }
  }

  void _targetBase(double p) {
    final targetX = GameConstants.baseX * GameConstants.cellSize + GameConstants.cellSize;
    final targetY = GameConstants.baseY * GameConstants.cellSize + GameConstants.cellSize;
    
    final dx = position.x - targetX;
    final dy = position.y - targetY;
    
    if (dx.abs() > dy.abs()) {
      direction = dx < 0 ? Direction.right : Direction.left;
    } else {
      direction = dy < 0 ? Direction.down : Direction.up;
    }
    
    if (p > 0.8) {
      _randomDirection();
    } else {
      turnDirection();
    }
  }

  void _randomDirection() {
    final directions = [Direction.up, Direction.down, Direction.left, Direction.right];
    directions.remove(direction);
    direction = directions[_random.nextInt(directions.length)];
    turnDirection();
  }

  bool _willCollide(double dt) {
    Vector2 nextPos = position.clone();
    
    switch (direction) {
      case Direction.up:
        nextPos.y -= speed * dt;
        break;
      case Direction.down:
        nextPos.y += speed * dt;
        break;
      case Direction.left:
        nextPos.x -= speed * dt;
        break;
      case Direction.right:
        nextPos.x += speed * dt;
        break;
    }
    
    final halfSize = GameConstants.tankSize / 2;
    if (nextPos.x < halfSize || nextPos.x > GameConstants.mapPixelWidth - halfSize ||
        nextPos.y < halfSize || nextPos.y > GameConstants.mapPixelHeight - halfSize) {
      return true;
    }
    
    for (final brick in game.bricks) {
      if (brick.type == BrickType.bush || brick.type == BrickType.ice) continue;
      if (_checkCollisionWithBrick(nextPos, brick)) return true;
    }
    
    if (game.player1 != null && _checkCollisionWithTank(nextPos, game.player1!.position)) return true;
    if (game.player2 != null && _checkCollisionWithTank(nextPos, game.player2!.position)) return true;
    
    for (final enemy in game.enemies) {
      if (enemy == this) continue;
      if (_checkCollisionWithTank(nextPos, enemy.position)) return true;
    }
    
    if (game.baseEagle != null && _checkCollisionWithBase(nextPos)) return true;
    
    return false;
  }

  bool _checkCollisionWithBrick(Vector2 nextPos, Brick brick) {
    final tankRect = Rect.fromCenter(
      center: Offset(nextPos.x, nextPos.y),
      width: GameConstants.tankSize - 4,
      height: GameConstants.tankSize - 4,
    );
    
    final brickRect = Rect.fromLTWH(
      brick.position.x,
      brick.position.y,
      GameConstants.cellSize.toDouble(),
      GameConstants.cellSize.toDouble(),
    );
    
    return tankRect.overlaps(brickRect);
  }

  bool _checkCollisionWithTank(Vector2 nextPos, Vector2 otherPos) {
    return nextPos.distanceTo(otherPos) < GameConstants.tankSize - 4;
  }

  bool _checkCollisionWithBase(Vector2 nextPos) {
    final basePos = game.baseEagle!.position;
    final tankRect = Rect.fromCenter(
      center: Offset(nextPos.x, nextPos.y),
      width: GameConstants.tankSize - 4,
      height: GameConstants.tankSize - 4,
    );
    
    final baseRect = Rect.fromCenter(
      center: Offset(basePos.x, basePos.y),
      width: 32,
      height: 32,
    );
    
    return tankRect.overlaps(baseRect);
  }

  @override
  void takeDamage(Bullet bullet) {
    if (_isSpawning) return;
    
    if (armour > 0) {
      armour--;
      game.audioManager.playHit();

      _loadSprites();
      
      return;
    }
    
    isDestroyed = true;
    state = TankState.dead;

    game.add(TankExplosion(position: position.clone()));
    
    PlayerId? killedBy;
    if (bullet.owner is PlayerTank) {
      killedBy = (bullet.owner as PlayerTank).playerId;

      int points = _getPointsForType();
      game.add(ScorePopup(
        position: position.clone(),
        points: points,
      ));
    }
    
    game.destroyEnemy(this, killedBy);
  }

  int _getPointsForType() {
    switch (type) {
      case EnemyType.typeA:
        return 100;
      case EnemyType.typeB:
        return 200;
      case EnemyType.typeC:
        return 300;
      case EnemyType.typeD:
        return 400;
    }
  }
}
