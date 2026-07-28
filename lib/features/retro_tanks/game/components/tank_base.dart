import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import '../game_state.dart';
import '../retro_tanks_game.dart';
import 'bullet.dart';

abstract class TankBase extends PositionComponent with HasGameRef<RetroTanksGame>, CollisionCallbacks {
  Direction direction = Direction.up;
  Direction lastDirection = Direction.up;
  
  double speed = GameConstants.playerSpeed;
  bool isInvincible = false;
  bool isFreeze = false;
  bool hasShip = false;
  bool isOnIce = false;
  bool isDestroyed = false;
  bool isMoving = false;
  
  int life = 1;
  int armour = 0;
  int bulletMax = 1;
  BulletPower bulletPower = BulletPower.normal;
  TankState state = TankState.idle;
  
  final List<Bullet> activeBullets = [];
  
  double shootCooldown = 0;
  double invincibleTimer = 0;
  double slideTime = 0;

  double iceSlideSpeed = 0;
  Direction? iceSlideDirection;

  Map<Direction, List<Sprite>> directionSprites = {};
  Sprite? currentSprite;
  Sprite? sprite1;
  Sprite? sprite2;
  double animTimer = 0;
  bool animFrame = false;

  Color bodyColor;
  Color trackColor;
  
  late RectangleHitbox hitbox;

  TankBase({
    required Vector2 position,
    required this.bodyColor,
    required this.trackColor,
  }) : super(
    position: position,
    size: Vector2.all(GameConstants.tankSize),
    anchor: Anchor.center,
  );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    hitbox = RectangleHitbox(
      size: Vector2.all(GameConstants.tankSize - 4),
      position: Vector2.all(2),
    );
    add(hitbox);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);


    double rotationAngle = 0;
    switch (direction) {
      case Direction.up:
        rotationAngle = 3.14159; // 180° - спрайт изначально смотрит вниз
        break;
      case Direction.down:
        rotationAngle = 0; // 0° - спрайт смотрит вниз по умолчанию
        break;
      case Direction.left:
        rotationAngle = 1.5708; // 90° по часовой
        break;
      case Direction.right:
        rotationAngle = -1.5708; // -90° (270°)
        break;
    }
    canvas.rotate(rotationAngle);
    canvas.translate(-size.x / 2, -size.y / 2);

    if (currentSprite != null) {
      currentSprite!.render(canvas, size: size);
    } else {
      _drawTankFallback(canvas);
    }
    
    canvas.restore();
  }

  void _drawTankFallback(Canvas canvas) {
    final bodyPaint = Paint()..color = bodyColor;
    final trackPaint = Paint()..color = trackColor;

    canvas.drawRect(Rect.fromLTWH(2, 2, 6, size.y - 4), trackPaint);
    canvas.drawRect(Rect.fromLTWH(size.x - 8, 2, 6, size.y - 4), trackPaint);

    canvas.drawRect(Rect.fromLTWH(6, 6, size.x - 12, size.y - 12), bodyPaint);

    canvas.drawOval(
      Rect.fromLTWH(8, 10, size.x - 16, size.y - 16),
      Paint()..color = bodyColor.withOpacity(0.8),
    );

    canvas.drawRect(
      Rect.fromLTWH(size.x / 2 - 2, 0, 4, size.y / 2 - 2),
      bodyPaint,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (isDestroyed || state == TankState.dead) return;

    if (isMoving) {
      animTimer += dt;
      if (animTimer >= 0.08) {
        animTimer = 0;
        animFrame = !animFrame;
        final newSprite = animFrame ? sprite2 : sprite1;
        if (newSprite != null) {
          currentSprite = newSprite;
        }
      }
    }
    
    if (shootCooldown > 0) {
      shootCooldown -= dt;
    }
    
    if (invincibleTimer > 0) {
      invincibleTimer -= dt;
      if (invincibleTimer <= 0) {
        isInvincible = false;
      }
    }
    
    activeBullets.removeWhere((b) => b.isDestroyed);
  }

  void move(double dt) {
    if (isFreeze || state != TankState.start) return;
    
    Vector2 velocity = Vector2.zero();
    
    switch (direction) {
      case Direction.up:
        velocity = Vector2(0, -speed);
        break;
      case Direction.down:
        velocity = Vector2(0, speed);
        break;
      case Direction.left:
        velocity = Vector2(-speed, 0);
        break;
      case Direction.right:
        velocity = Vector2(speed, 0);
        break;
    }

    if (isOnIce) {
      iceSlideDirection = direction;
      iceSlideSpeed = speed;
    }
    
    final newX = position.x + velocity.x * dt;
    final newY = position.y + velocity.y * dt;
    
    final halfSize = GameConstants.tankSize / 2;
    
    if (newX >= halfSize && newX <= GameConstants.mapPixelWidth - halfSize) {
      position.x = newX;
    }
    if (newY >= halfSize && newY <= GameConstants.mapPixelHeight - halfSize) {
      position.y = newY;
    }
  }

  void slideOnIce(double dt) {
    if (!isOnIce || iceSlideDirection == null || iceSlideSpeed <= 0) return;
    if (isFreeze || state != TankState.start) return;

    iceSlideSpeed -= 100 * dt;
    if (iceSlideSpeed <= 0) {
      iceSlideSpeed = 0;
      iceSlideDirection = null;
      return;
    }
    
    Vector2 velocity = Vector2.zero();
    switch (iceSlideDirection!) {
      case Direction.up:
        velocity = Vector2(0, -iceSlideSpeed);
        break;
      case Direction.down:
        velocity = Vector2(0, iceSlideSpeed);
        break;
      case Direction.left:
        velocity = Vector2(-iceSlideSpeed, 0);
        break;
      case Direction.right:
        velocity = Vector2(iceSlideSpeed, 0);
        break;
    }
    
    final newX = position.x + velocity.x * dt;
    final newY = position.y + velocity.y * dt;
    
    final halfSize = GameConstants.tankSize / 2;
    
    if (newX >= halfSize && newX <= GameConstants.mapPixelWidth - halfSize) {
      position.x = newX;
    }
    if (newY >= halfSize && newY <= GameConstants.mapPixelHeight - halfSize) {
      position.y = newY;
    }
  }

  void turnDirection() {
    if (direction == Direction.left || direction == Direction.right) {
      position.y = (position.y / GameConstants.cellSize).round() * GameConstants.cellSize.toDouble();
    } else {
      position.x = (position.x / GameConstants.cellSize).round() * GameConstants.cellSize.toDouble();
    }
  }

  bool fire() {
    if (shootCooldown > 0) return false;
    if (activeBullets.length >= bulletMax) return false;
    
    final bullet = Bullet(
      position: position.clone(),
      direction: direction,
      power: bulletPower,
      owner: this,
      game: gameRef,
    );
    
    activeBullets.add(bullet);
    gameRef.addBullet(bullet);
    shootCooldown = 0.3;
    
    return true;
  }

  void startInvincibility(double duration) {
    isInvincible = true;
    invincibleTimer = duration;
  }

  void setFreeze(bool freeze) {
    isFreeze = freeze;
    if (freeze) {
      state = TankState.freeze;
    } else {
      state = TankState.start;
    }
  }

  void setShip(bool value) {
    hasShip = value;
  }

  void takeDamage(Bullet bullet);
}
