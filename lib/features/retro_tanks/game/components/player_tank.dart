import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import '../game_state.dart';
import '../retro_tanks_game.dart';
import 'tank_base.dart';
import 'bullet.dart';
import 'brick.dart';
import 'bonus.dart';
import 'explosion.dart';

class PlayerTank extends TankBase {
  final PlayerId playerId;
  final RetroTanksGame game;
  
  TankLevel level = TankLevel.min;
  bool _isInitializing = true;
  double _initTimer = 1.5;

  InvincibilityShield? _shield;

  SpawnEffect? _spawnEffect;

  Sprite? _shipSprite1;
  Sprite? _shipSprite2;
  double _shipAnimTimer = 0;
  bool _shipAnimFrame = false;

  bool _wasMoving = false;

  PlayerTank({
    required this.playerId,
    required Vector2 position,
    required this.game,
  }) : super(
    position: position,
    bodyColor: playerId == PlayerId.p1 
        ? const Color(0xFF5EA77B)
        : const Color(0xFFD4A84B),
    trackColor: playerId == PlayerId.p1 
        ? const Color(0xFF0D472F) 
        : const Color(0xFF8B7435),
  ) {
    speed = GameConstants.playerSpeed;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _loadSprites();
    await _loadShipSprites();
    state = TankState.idle;

    _spawnEffect = SpawnEffect(
      position: Vector2(size.x / 2, size.y / 2),
      onComplete: () {
        _spawnEffect = null;
      },
    );
    add(_spawnEffect!);
  }

  Future<void> _loadSprites() async {
    try {
      if (playerId == PlayerId.p1) {

        int spriteLevel = _getSpriteLevel();
        final image1 = await gameRef.images.load('retro_tanks/sprites/tank$spriteLevel.png');
        final image2 = await gameRef.images.load('retro_tanks/sprites/tank$spriteLevel-1.png');
        sprite1 = Sprite(image1);
        sprite2 = Sprite(image2);
      } else {


        int spriteLevel = _getSpriteLevel();
        int p2SpriteBase = 20 + (spriteLevel - 1) * 2 + 1;
        final image1 = await gameRef.images.load('retro_tanks/sprites/player$p2SpriteBase.png');
        final image2 = await gameRef.images.load('retro_tanks/sprites/player${p2SpriteBase + 1}.png');
        sprite1 = Sprite(image1);
        sprite2 = Sprite(image2);
      }
      
      currentSprite = sprite1;
    } catch (e) {
      print('Failed to load player sprites: $e');
    }
  }

  Future<void> _loadShipSprites() async {
    try {
      final image1 = await gameRef.images.load('retro_tanks/sprites/ship1.png');
      final image2 = await gameRef.images.load('retro_tanks/sprites/ship2.png');
      _shipSprite1 = Sprite(image1);
      _shipSprite2 = Sprite(image2);
    } catch (e) {
      print('Failed to load ship sprites: $e');
    }
  }

  int _getSpriteLevel() {
    switch (level) {
      case TankLevel.min:
        return 1;
      case TankLevel.medium:
        return 2;
      case TankLevel.large:
        return 3;
      case TankLevel.super_:
        return 4;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (_isInitializing) {
      _initTimer -= dt;
      
      if (_initTimer <= 0) {
        _isInitializing = false;
        state = TankState.start;
        startInvincibility(3.0);
      }
      return;
    }

    if (_shield != null && isInvincible) {
      _shield!.position = Vector2(size.x / 2, size.y / 2);
    }

    if (!isInvincible && _shield != null) {
      _shield!.removeFromParent();
      _shield = null;
    }

    if (hasShip) {
      _shipAnimTimer += dt;
      if (_shipAnimTimer >= 0.2) {
        _shipAnimTimer = 0;
        _shipAnimFrame = !_shipAnimFrame;
      }
    }

    _checkIceCollision();

    _handleMoveSounds();

    if (isOnIce && isMoving) {
      game.audioManager.playSlide();
    }
    
    if (isMoving && state == TankState.start) {
      if (!_willCollide(dt)) {
        move(dt);
      }
    } else if (isOnIce && !isMoving) {

      if (!_willCollideSlide(dt)) {
        slideOnIce(dt);
      } else {

        iceSlideSpeed = 0;
        iceSlideDirection = null;
      }
    }
  }
  
  void _handleMoveSounds() {
    if (isMoving && !_wasMoving) {

      game.audioManager.stopIdleSound();
      game.audioManager.startMoveSound();
      _wasMoving = true;
    } else if (!isMoving && _wasMoving) {

      game.audioManager.stopMoveSound();
      game.audioManager.startIdleSound();
      _wasMoving = false;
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
  
  bool _willCollideSlide(double dt) {
    if (iceSlideDirection == null || iceSlideSpeed <= 0) return false;
    
    Vector2 nextPos = position.clone();
    
    switch (iceSlideDirection!) {
      case Direction.up:
        nextPos.y -= iceSlideSpeed * dt;
        break;
      case Direction.down:
        nextPos.y += iceSlideSpeed * dt;
        break;
      case Direction.left:
        nextPos.x -= iceSlideSpeed * dt;
        break;
      case Direction.right:
        nextPos.x += iceSlideSpeed * dt;
        break;
    }
    
    final halfSize = GameConstants.tankSize / 2;
    if (nextPos.x < halfSize || nextPos.x > GameConstants.mapPixelWidth - halfSize ||
        nextPos.y < halfSize || nextPos.y > GameConstants.mapPixelHeight - halfSize) {
      return true;
    }
    
    for (final brick in game.bricks) {
      if (brick.type == BrickType.bush || brick.type == BrickType.ice) continue;
      if (brick.type == BrickType.water && hasShip) continue;
      if (_checkCollisionWithBrick(nextPos, brick)) return true;
    }
    
    for (final enemy in game.enemies) {
      if (_checkCollisionWithTank(nextPos, enemy.position)) return true;
    }
    
    if (game.baseEagle != null && _checkCollisionWithBase(nextPos)) return true;
    
    return false;
  }

  @override
  void render(Canvas canvas) {

    if (_isInitializing && _spawnEffect != null) {
      return;
    }
    
    super.render(canvas);

    if (hasShip) {
      _drawShip(canvas);
    }
  }

  void _drawShip(Canvas canvas) {
    final shipSprite = _shipAnimFrame ? _shipSprite2 : _shipSprite1;
    
    if (shipSprite != null) {
      shipSprite.render(
        canvas,
        position: Vector2(-4, -4),
        size: Vector2(size.x + 8, size.y + 8),
      );
    } else {

      final shipPaint = Paint()
        ..color = Colors.brown
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-2, -2, size.x + 4, size.y + 4),
          const Radius.circular(4),
        ),
        shipPaint,
      );
    }
  }

  @override
  void startInvincibility(double duration) {
    super.startInvincibility(duration);

    if (_shield == null) {
      _shield = InvincibilityShield();
      _shield!.position = Vector2(size.x / 2, size.y / 2);
      add(_shield!);
    }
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

      if (brick.type == BrickType.water && hasShip) continue;
      
      if (_checkCollisionWithBrick(nextPos, brick)) return true;
    }
    
    for (final enemy in game.enemies) {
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

  void setDirection(Direction newDirection) {
    if (_isInitializing || isFreeze) return;
    
    if (direction != newDirection) {
      lastDirection = direction;
      direction = newDirection;
      turnDirection();
    }
    isMoving = true;
  }

  void stop() {
    isMoving = false;
  }

  void upgrade() {
    switch (level) {
      case TankLevel.min:
        level = TankLevel.medium;
        bulletPower = BulletPower.fast;
        break;
      case TankLevel.medium:
        level = TankLevel.large;
        bulletPower = BulletPower.fast;
        bulletMax = 2;
        break;
      case TankLevel.large:
        level = TankLevel.super_;
        bulletPower = BulletPower.super_;
        bulletMax = 2;
        break;
      case TankLevel.super_:
        break;
    }
    _loadSprites();
  }

  void upgradeToMax() {
    level = TankLevel.super_;
    bulletPower = BulletPower.super_;
    bulletMax = 2;
    armour = 1;
    _loadSprites();
  }

  @override
  void takeDamage(Bullet bullet) {
    if (isInvincible || _isInitializing) return;
    
    if (hasShip) {
      setShip(false);
      return;
    }
    
    if (armour > 0) {
      armour--;
      if (level == TankLevel.super_) {
        level = TankLevel.large;
        bulletPower = BulletPower.fast;
      }
      _loadSprites();
      game.audioManager.playHit();
      return;
    }
    
    isDestroyed = true;
    state = TankState.dead;

    game.audioManager.stopMoveSound();
    game.audioManager.stopIdleSound();

    game.add(TankExplosion(position: position.clone()));
    
    game.destroyPlayer(this);
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    
    if (other is BonusItem) {
      game.applyBonus(other.type, playerId);
      game.removeBonus(other);
    }
  }
  
  @override
  void onRemove() {

    game.audioManager.stopMoveSound();
    game.audioManager.stopIdleSound();
    super.onRemove();
  }
}
