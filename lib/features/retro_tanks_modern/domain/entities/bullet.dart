import 'dart:ui';
import 'package:equatable/equatable.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/position.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/direction.dart';

class Bullet extends Equatable {
  final String id;
  final Position position;
  final Direction direction;
  final bool isPlayerBullet;
  final double speed;
  final bool canDestroySteel;

  const Bullet({
    required this.id,
    required this.position,
    required this.direction,
    required this.isPlayerBullet,
    this.speed = 96.0, // 6 tiles/second
    this.canDestroySteel = false,
  });

  Rect get boundingBox {
    return Rect.fromLTWH(position.x + 6, position.y + 6, 4, 4); // Small hitbox
  }

  Bullet move(double deltaTime) {
    final displacement = speed * deltaTime;
    final delta = direction.delta;
    final newPosition = Position(
      x: position.x + delta.x * displacement,
      y: position.y + delta.y * displacement,
    );

    return copyWith(position: newPosition);
  }

  bool isOutOfBounds({required double mapWidth, required double mapHeight}) {
    return position.x < 0 ||
        position.x > mapWidth ||
        position.y < 0 ||
        position.y > mapHeight;
  }

  @override
  List<Object?> get props => [
        id,
        position,
        direction,
        isPlayerBullet,
        speed,
        canDestroySteel,
      ];

  Bullet copyWith({
    String? id,
    Position? position,
    Direction? direction,
    bool? isPlayerBullet,
    double? speed,
    bool? canDestroySteel,
  }) {
    return Bullet(
      id: id ?? this.id,
      position: position ?? this.position,
      direction: direction ?? this.direction,
      isPlayerBullet: isPlayerBullet ?? this.isPlayerBullet,
      speed: speed ?? this.speed,
      canDestroySteel: canDestroySteel ?? this.canDestroySteel,
    );
  }
}



