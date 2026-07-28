import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../retro_tanks_game.dart';

class TankExplosion extends PositionComponent with HasGameRef<RetroTanksGame> {
  final List<Sprite> _sprites = [];
  int _currentFrame = 0;
  double _frameTimer = 0;
  static const double _frameDuration = 0.08;
  bool _isFinished = false;

  TankExplosion({
    required Vector2 position,
  }) : super(
    position: position,
    size: Vector2(64, 64),
    anchor: Anchor.center,
  );

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    for (int i = 1; i <= 5; i++) {
      try {
        final image = await gameRef.images.load('retro_tanks/sprites/big_explosion_$i.png');
        _sprites.add(Sprite(image));
      } catch (e) {
        print('Failed to load explosion sprite $i: $e');
      }
    }

    gameRef.audioManager.playTankDestroy();
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (_isFinished) return;
    
    _frameTimer += dt;
    if (_frameTimer >= _frameDuration) {
      _frameTimer = 0;
      _currentFrame++;
      
      if (_currentFrame >= _sprites.length) {
        _isFinished = true;
        removeFromParent();
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    if (_sprites.isNotEmpty && _currentFrame < _sprites.length) {
      _sprites[_currentFrame].render(canvas, size: size);
    } else {

      final paint = Paint()
        ..color = Colors.orange.withOpacity(1 - _currentFrame / 5);
      canvas.drawCircle(
        Offset(size.x / 2, size.y / 2),
        size.x / 2 * (1 - _currentFrame / 5),
        paint,
      );
    }
  }
}

class BulletExplosion extends PositionComponent with HasGameRef<RetroTanksGame> {
  final List<Sprite> _sprites = [];
  int _currentFrame = 0;
  double _frameTimer = 0;
  static const double _frameDuration = 0.05;
  bool _isFinished = false;

  BulletExplosion({
    required Vector2 position,
  }) : super(
    position: position,
    size: Vector2(32, 32),
    anchor: Anchor.center,
  );

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    for (int i = 1; i <= 3; i++) {
      try {
        final image = await gameRef.images.load('retro_tanks/sprites/bullet_explosion_$i.png');
        _sprites.add(Sprite(image));
      } catch (e) {
        print('Failed to load bullet explosion sprite $i: $e');
      }
    }

    gameRef.audioManager.playBulletHit();
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (_isFinished) return;
    
    _frameTimer += dt;
    if (_frameTimer >= _frameDuration) {
      _frameTimer = 0;
      _currentFrame++;
      
      if (_currentFrame >= _sprites.length) {
        _isFinished = true;
        removeFromParent();
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    if (_sprites.isNotEmpty && _currentFrame < _sprites.length) {
      _sprites[_currentFrame].render(canvas, size: size);
    } else {

      final paint = Paint()..color = Colors.yellow;
      canvas.drawCircle(
        Offset(size.x / 2, size.y / 2),
        size.x / 4,
        paint,
      );
    }
  }
}

class SpawnEffect extends PositionComponent with HasGameRef<RetroTanksGame> {
  final List<Sprite> _sprites = [];
  int _currentFrame = 0;
  double _frameTimer = 0;
  static const double _frameDuration = 0.1;
  int _loopCount = 0;
  static const int _maxLoops = 4;
  bool _isFinished = false;
  final VoidCallback? onComplete;

  SpawnEffect({
    required Vector2 position,
    this.onComplete,
  }) : super(
    position: position,
    size: Vector2(32, 32),
    anchor: Anchor.center,
  );

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    for (int i = 1; i <= 4; i++) {
      try {
        final image = await gameRef.images.load('retro_tanks/sprites/appear_$i.png');
        _sprites.add(Sprite(image));
      } catch (e) {
        print('Failed to load appear sprite $i: $e');
      }
    }
  }

  bool get isFinished => _isFinished;

  @override
  void update(double dt) {
    super.update(dt);
    
    if (_isFinished) return;
    
    _frameTimer += dt;
    if (_frameTimer >= _frameDuration) {
      _frameTimer = 0;
      _currentFrame++;
      
      if (_currentFrame >= _sprites.length) {
        _currentFrame = 0;
        _loopCount++;
        
        if (_loopCount >= _maxLoops) {
          _isFinished = true;
          onComplete?.call();
          removeFromParent();
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    if (_sprites.isNotEmpty && _currentFrame < _sprites.length) {
      _sprites[_currentFrame].render(canvas, size: size);
    } else {

      final time = DateTime.now().millisecondsSinceEpoch / 100;
      final paint = Paint()
        ..color = Colors.white.withOpacity((time % 2).toDouble())
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      
      canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), paint);
    }
  }
}

class InvincibilityShield extends PositionComponent with HasGameRef<RetroTanksGame> {
  Sprite? _sprite1;
  Sprite? _sprite2;
  double _frameTimer = 0;
  bool _useSecondFrame = false;
  static const double _frameDuration = 0.1;

  InvincibilityShield() : super(
    size: Vector2(36, 36),
    anchor: Anchor.center,
  );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    try {
      final image1 = await gameRef.images.load('retro_tanks/sprites/invincible1.png');
      final image2 = await gameRef.images.load('retro_tanks/sprites/invincible2.png');
      _sprite1 = Sprite(image1);
      _sprite2 = Sprite(image2);
    } catch (e) {
      print('Failed to load invincibility sprites: $e');
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    _frameTimer += dt;
    if (_frameTimer >= _frameDuration) {
      _frameTimer = 0;
      _useSecondFrame = !_useSecondFrame;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    final sprite = _useSecondFrame ? _sprite2 : _sprite1;
    
    if (sprite != null) {
      sprite.render(canvas, size: size);
    } else {

      final time = DateTime.now().millisecondsSinceEpoch / 100;
      final alpha = ((time % 10) / 10 * 255).toInt();
      
      final paint = Paint()
        ..color = Colors.white.withAlpha(alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      
      canvas.drawOval(Rect.fromLTWH(0, 0, size.x, size.y), paint);
    }
  }
}
















