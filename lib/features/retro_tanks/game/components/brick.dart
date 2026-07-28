import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import '../game_state.dart';
import '../retro_tanks_game.dart';

class Brick extends PositionComponent with HasGameRef<RetroTanksGame> {
  BrickType type;
  
  int gridX;
  int gridY;
  
  List<bool> blockMask = [true, true, true, true];
  
  Sprite? _sprite;
  double _waterAnimTimer = 0;
  bool _waterFrame = false;

  Brick({
    required Vector2 gridPosition,
    required this.type,
  }) : gridX = gridPosition.x.toInt(),
       gridY = gridPosition.y.toInt(),
       super(
         position: Vector2(
           gridPosition.x * GameConstants.cellSize,
           gridPosition.y * GameConstants.cellSize,
         ),
         size: Vector2.all(GameConstants.cellSize.toDouble()),
       );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _loadSprite();
    
    if (type != BrickType.bush && type != BrickType.ice) {
      add(RectangleHitbox(size: size));
    }
    
    if (type == BrickType.bush) {
      priority = 10;
    }
  }

  Future<void> _loadSprite() async {
    try {
      String spriteName = _getSpriteName();
      final image = await gameRef.images.load('retro_tanks/sprites/$spriteName.png');
      _sprite = Sprite(image);
    } catch (e) {
      print('Failed to load brick sprite: $e');
    }
  }

  String _getSpriteName() {
    switch (type) {
      case BrickType.wall:
        return 'brick';
      case BrickType.stone:
        return 'stone';
      case BrickType.water:
        return _waterFrame ? 'water2' : 'water1';
      case BrickType.bush:
        return 'bush';
      case BrickType.ice:
        return 'ice';
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (type == BrickType.water) {
      _waterAnimTimer += dt;
      if (_waterAnimTimer >= 0.5) {
        _waterAnimTimer = 0;
        _waterFrame = !_waterFrame;
        _loadSprite();
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    if (type == BrickType.wall && !blockMask.every((b) => b)) {
      _renderPartialWall(canvas);
    } else if (_sprite != null) {
      _sprite!.render(canvas, size: size);
    } else {
      _renderFallback(canvas);
    }
  }

  void _renderPartialWall(Canvas canvas) {
    final halfSize = size.x / 2;
    
    for (int i = 0; i < 4; i++) {
      if (!blockMask[i]) continue;
      
      final x = (i % 2) * halfSize;
      final y = (i ~/ 2) * halfSize;
      
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(x, y, halfSize, halfSize));
      
      if (_sprite != null) {
        _sprite!.render(canvas, size: size);
      } else {
        _drawWallFallback(canvas);
      }
      
      canvas.restore();
    }
  }

  void _renderFallback(Canvas canvas) {
    switch (type) {
      case BrickType.wall:
        _drawWallFallback(canvas);
        break;
      case BrickType.stone:
        _drawStoneFallback(canvas);
        break;
      case BrickType.water:
        _drawWaterFallback(canvas);
        break;
      case BrickType.bush:
        _drawBushFallback(canvas);
        break;
      case BrickType.ice:
        _drawIceFallback(canvas);
        break;
    }
  }

  void _drawWallFallback(Canvas canvas) {
    final brickPaint = Paint()..color = const Color(0xFFB85C38);
    final mortarPaint = Paint()..color = const Color(0xFF6B3A2A);
    
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), mortarPaint);
    canvas.drawRect(Rect.fromLTWH(1, 1, size.x - 2, size.y / 2 - 1), brickPaint);
    canvas.drawRect(Rect.fromLTWH(1, size.y / 2 + 1, size.x / 2 - 1, size.y / 2 - 2), brickPaint);
    canvas.drawRect(Rect.fromLTWH(size.x / 2 + 1, size.y / 2 + 1, size.x / 2 - 2, size.y / 2 - 2), brickPaint);
  }

  void _drawStoneFallback(Canvas canvas) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), Paint()..color = const Color(0xFFAAAAAA));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..color = const Color(0xFF666666)..style = PaintingStyle.stroke..strokeWidth = 1,
    );
  }

  void _drawWaterFallback(Canvas canvas) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), Paint()..color = const Color(0xFF1E90FF));
  }

  void _drawBushFallback(Canvas canvas) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), Paint()..color = const Color(0xFF228B22));
  }

  void _drawIceFallback(Canvas canvas) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), Paint()..color = const Color(0xFFADD8E6));
  }

  void damage(Direction bulletDirection) {
    if (type != BrickType.wall) return;
    
    switch (bulletDirection) {
      case Direction.down:
        if (!blockMask[0] && !blockMask[1]) {
          blockMask[2] = false;
          blockMask[3] = false;
        } else {
          blockMask[0] = false;
          blockMask[1] = false;
        }
        break;
      case Direction.up:
        if (!blockMask[2] && !blockMask[3]) {
          blockMask[0] = false;
          blockMask[1] = false;
        } else {
          blockMask[2] = false;
          blockMask[3] = false;
        }
        break;
      case Direction.right:
        if (!blockMask[0] && !blockMask[2]) {
          blockMask[1] = false;
          blockMask[3] = false;
        } else {
          blockMask[0] = false;
          blockMask[2] = false;
        }
        break;
      case Direction.left:
        if (!blockMask[1] && !blockMask[3]) {
          blockMask[0] = false;
          blockMask[2] = false;
        } else {
          blockMask[1] = false;
          blockMask[3] = false;
        }
        break;
    }
    
    if (!blockMask.any((b) => b)) {
      gameRef.removeBrick(this);
    }
  }

  void changeType(BrickType newType) {
    type = newType;
    blockMask = [true, true, true, true];
    _loadSprite();
  }
}
















