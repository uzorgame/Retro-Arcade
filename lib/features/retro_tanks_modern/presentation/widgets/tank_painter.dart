import 'package:flutter/material.dart';
import 'package:retro_arcade_collection/core/constants/retro_tanks_colors.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/game_state.dart' as domain;
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/position.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/direction.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/bullet.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/power_up.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/tile.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/tile_type.dart';

class TankPainter extends CustomPainter {
  final domain.TankGameState gameState;

  TankPainter({required this.gameState});

  @override
  void paint(Canvas canvas, Size size) {

    _drawTiles(canvas, size);

    _drawBase(canvas);

    if (gameState.playerTank != null) {
      _drawTank(canvas, gameState.playerTank!.position, gameState.playerTank!.direction,
          RetroTanksColors.playerTank, gameState.playerTank!.hasShield);
    }

    for (final enemy in gameState.enemies) {
      _drawTank(canvas, enemy.position, enemy.direction, enemy.currentColor, false);
    }

    for (final bullet in gameState.bullets) {
      _drawBullet(canvas, bullet);
    }

    for (final powerUp in gameState.powerUps) {
      _drawPowerUp(canvas, powerUp);
    }
  }

  void _drawTiles(Canvas canvas, Size size) {
    final tileSize = 16.0;

    for (int y = 0; y < 13; y++) {
      for (int x = 0; x < 13; x++) {
        final tilePos = Offset(x * tileSize, y * tileSize);
        final tile = gameState.tiles[
            Position(x: x.toDouble(), y: y.toDouble())];

        if (tile != null) {
          final paint = Paint()..color = tile.type.color;
          canvas.drawRect(
            Rect.fromLTWH(tilePos.dx, tilePos.dy, tileSize, tileSize),
            paint,
          );
        }
      }
    }
  }

  void _drawBase(Canvas canvas) {
    final basePos = gameState.currentLevel.basePosition;
    final paint = Paint()
      ..color = gameState.isBaseDestroyed
          ? RetroTanksColors.baseDead
          : RetroTanksColors.baseAlive;

    canvas.drawRect(
      Rect.fromLTWH(basePos.x * 16, basePos.y * 16, 32, 32),
      paint,
    );
  }

  void _drawTank(Canvas canvas, Position position, Direction direction,
      Color color, bool hasShield) {
    final paint = Paint()..color = color;
    final rect = Rect.fromLTWH(position.x, position.y, 16, 16);

    canvas.drawRect(rect, paint);

    final center = Offset(position.x + 8, position.y + 8);
    final directionPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2;

    switch (direction) {
      case Direction.up:
        canvas.drawLine(center, Offset(center.dx, center.dy - 6), directionPaint);
        break;
      case Direction.down:
        canvas.drawLine(center, Offset(center.dx, center.dy + 6), directionPaint);
        break;
      case Direction.left:
        canvas.drawLine(center, Offset(center.dx - 6, center.dy), directionPaint);
        break;
      case Direction.right:
        canvas.drawLine(center, Offset(center.dx + 6, center.dy), directionPaint);
        break;
    }

    if (hasShield) {
      final shieldPaint = Paint()
        ..color = RetroTanksColors.powerUpHelmet.withOpacity(0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(center, 10, shieldPaint);
    }
  }

  void _drawBullet(Canvas canvas, Bullet bullet) {
    final paint = Paint()
      ..color = bullet.isPlayerBullet
          ? RetroTanksColors.playerBullet
          : RetroTanksColors.enemyBullet;
    canvas.drawCircle(
      Offset(bullet.position.x + 8, bullet.position.y + 8),
      2,
      paint,
    );
  }

  void _drawPowerUp(Canvas canvas, PowerUp powerUp) {
    final paint = Paint()..color = powerUp.type.color;
    final pos = powerUp.pixelPosition;
    canvas.drawRect(
      Rect.fromLTWH(pos.x, pos.y, 16, 16),
      paint,
    );
  }

  @override
  bool shouldRepaint(TankPainter oldDelegate) {
    return oldDelegate.gameState != gameState;
  }
}


