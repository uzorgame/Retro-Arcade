import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../retro_tanks_game.dart';


class ScorePopup extends PositionComponent with HasGameRef<RetroTanksGame> {
  final int points;
  double _lifeTime = 1.0;

  ScorePopup({
    required Vector2 position,
    required this.points,
  }) : super(
    position: position,
    size: Vector2(32, 16),
    anchor: Anchor.center,
  );

  @override
  void update(double dt) {
    super.update(dt);
    
    _lifeTime -= dt;

    position.y -= 20 * dt;
    
    if (_lifeTime <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final textPainter = TextPainter(
      text: TextSpan(
        text: '$points',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.x - textPainter.width) / 2,
        (size.y - textPainter.height) / 2,
      ),
    );
  }
}















