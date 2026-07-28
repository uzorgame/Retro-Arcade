import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import '../game_state.dart';
import '../retro_tanks_game.dart';

class BonusItem extends PositionComponent with HasGameRef<RetroTanksGame>, CollisionCallbacks {
  final BonusType type;
  final RetroTanksGame game;
  
  Sprite? _sprite;
  double _blinkTimer = 0;
  bool _visible = true;
  double _lifeTime = 15.0;

  BonusItem({
    required Vector2 position,
    required this.type,
    required this.game,
  }) : super(
    position: position,
    size: Vector2(28, 28),
    anchor: Anchor.center,
  );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    try {
      String spriteName = _getSpriteName();
      final image = await gameRef.images.load('retro_tanks/sprites/$spriteName.png');
      _sprite = Sprite(image);
    } catch (e) {
      print('Failed to load bonus sprite: $e');
    }
    
    add(RectangleHitbox(size: size, isSolid: false));
  }

  String _getSpriteName() {
    switch (type) {
      case BonusType.grenade:
        return 'bonus_grenade';
      case BonusType.helmet:
        return 'bonus_helmet';
      case BonusType.clock:
        return 'bonus_clock';
      case BonusType.shovel:
        return 'bonus_shovel';
      case BonusType.tank:
        return 'bonus_tank';
      case BonusType.star:
        return 'bonus_star';
      case BonusType.gun:
        return 'bonus_gun';
      case BonusType.boat:
        return 'bonus_boat';
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    _blinkTimer += dt;
    if (_blinkTimer >= 0.15) {
      _blinkTimer = 0;
      _visible = !_visible;
    }
    
    _lifeTime -= dt;
    if (_lifeTime <= 0) {
      game.removeBonus(this);
    }
  }

  @override
  void render(Canvas canvas) {
    if (!_visible) return;
    super.render(canvas);
    
    if (_sprite != null) {
      _sprite!.render(canvas, size: size);
    } else {
      _renderFallback(canvas);
    }
  }

  void _renderFallback(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.x, size.y), const Radius.circular(4)),
      Paint()..color = Colors.grey.shade800,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.x, size.y), const Radius.circular(4)),
      Paint()..color = Colors.amber..style = PaintingStyle.stroke..strokeWidth = 2,
    );
  }
}
















