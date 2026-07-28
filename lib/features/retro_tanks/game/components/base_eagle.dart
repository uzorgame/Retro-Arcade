import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import '../retro_tanks_game.dart';

class BaseEagle extends PositionComponent with HasGameRef<RetroTanksGame> {
  bool isDestroyed = false;
  
  Sprite? aliveSprite;
  Sprite? destroyedSprite;

  BaseEagle({
    required Vector2 position,
  }) : super(
    position: position,
    size: Vector2(32, 32),
    anchor: Anchor.center,
  );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    try {
      final aliveImage = await gameRef.images.load('retro_tanks/sprites/base1.png');
      final destroyedImage = await gameRef.images.load('retro_tanks/sprites/base2.png');
      aliveSprite = Sprite(aliveImage);
      destroyedSprite = Sprite(destroyedImage);
    } catch (e) {
      print('Failed to load base sprites: $e');
    }
    
    add(RectangleHitbox(size: size));
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    final sprite = isDestroyed ? destroyedSprite : aliveSprite;
    
    if (sprite != null) {
      sprite.render(canvas, size: size);
    } else {
      if (isDestroyed) {
        _drawDestroyedFallback(canvas);
      } else {
        _drawAliveFallback(canvas);
      }
    }
  }

  void _drawAliveFallback(Canvas canvas) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), Paint()..color = Colors.black);
    
    final eaglePaint = Paint()..color = const Color(0xFFFFD700);
    canvas.drawOval(Rect.fromLTWH(6, 10, 20, 18), eaglePaint);
    canvas.drawOval(Rect.fromLTWH(10, 2, 12, 12), eaglePaint);
    
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..color = const Color(0xFFFFD700)..style = PaintingStyle.stroke..strokeWidth = 2,
    );
  }

  void _drawDestroyedFallback(Canvas canvas) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), Paint()..color = const Color(0xFF333333));
    
    final debrisPaint = Paint()..color = const Color(0xFF666666);
    canvas.drawRect(Rect.fromLTWH(2, 2, 8, 6), debrisPaint);
    canvas.drawRect(Rect.fromLTWH(14, 4, 6, 8), debrisPaint);
    canvas.drawRect(Rect.fromLTWH(22, 2, 8, 5), debrisPaint);
  }

  void destroy() {
    isDestroyed = true;
  }
}
















