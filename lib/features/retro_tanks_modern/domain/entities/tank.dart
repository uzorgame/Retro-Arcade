import 'dart:ui';
import 'package:equatable/equatable.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/position.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/direction.dart';

class Tank extends Equatable {
  final Position position;
  final Direction direction;
  final int level; // 1-4 (power-up upgrades)
  final bool hasShield; // Helmet power-up
  final int lives;
  final double speed; // pixels per second
  final int maxBullets; // Simultaneous bullets allowed
  final bool isSpawning; // Spawn animation active

  const Tank({
    required this.position,
    required this.direction,
    this.level = 1,
    this.hasShield = false,
    required this.lives,
    this.speed = 32.0, // 2 tiles/second (16px/tile)
    int? maxBullets,
    this.isSpawning = false,
  }) : maxBullets = maxBullets ?? (level >= 2 ? 2 : 1);

  Rect get boundingBox {
    return Rect.fromLTWH(position.x, position.y, 16, 16);
  }

  Tank move(double deltaTime) {
    final displacement = speed * deltaTime;
    final delta = direction.delta;
    final newPosition = Position(
      x: position.x + delta.x * displacement,
      y: position.y + delta.y * displacement,
    );

    return copyWith(position: newPosition);
  }

  Tank changeDirection(Direction newDirection) {
    return copyWith(direction: newDirection);
  }

  Tank upgrade() {
    final newLevel = (level + 1).clamp(1, 4);
    return copyWith(
      level: newLevel,
      maxBullets: newLevel >= 2 ? 2 : 1,
    );
  }

  Tank activateShield({int duration = 10}) {
    return copyWith(hasShield: true);
  }

  Tank deactivateShield() {
    return copyWith(hasShield: false);
  }

  Tank takeDamage() {
    if (hasShield) {
      return copyWith(hasShield: false);
    }
    return copyWith(lives: (lives - 1).clamp(0, 99));
  }

  bool get isDead => lives <= 0;

  bool get canDestroySteel => level >= 4;

  double get bulletSpeed {
    switch (level) {
      case 1:
        return 96.0; // 6 tiles/second
      case 2:
        return 96.0;
      case 3:
        return 128.0; // 8 tiles/second
      case 4:
        return 128.0;
      default:
        return 96.0;
    }
  }

  @override
  List<Object?> get props => [
        position,
        direction,
        level,
        hasShield,
        lives,
        speed,
        maxBullets,
        isSpawning,
      ];

  Tank copyWith({
    Position? position,
    Direction? direction,
    int? level,
    bool? hasShield,
    int? lives,
    double? speed,
    int? maxBullets,
    bool? isSpawning,
  }) {
    return Tank(
      position: position ?? this.position,
      direction: direction ?? this.direction,
      level: level ?? this.level,
      hasShield: hasShield ?? this.hasShield,
      lives: lives ?? this.lives,
      speed: speed ?? this.speed,
      maxBullets: maxBullets ?? this.maxBullets,
      isSpawning: isSpawning ?? this.isSpawning,
    );
  }
}



