import 'dart:ui';
import 'package:equatable/equatable.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/position.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/direction.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/enemy_type.dart';
import 'package:retro_arcade_collection/core/constants/retro_tanks_colors.dart';
import 'package:flutter/material.dart';

class EnemyTank extends Equatable {
  final String id;
  final Position position;
  final Direction direction;
  final EnemyType type;
  final int health;
  final bool dropsPowerUp;
  final double lastShotTime; // For AI shooting logic
  final double lastDirectionChange; // For AI movement logic

  EnemyTank({
    required this.id,
    required this.position,
    required this.direction,
    required this.type,
    int? health,
    this.dropsPowerUp = false,
    this.lastShotTime = 0,
    this.lastDirectionChange = 0,
  }) : health = health ?? type.maxHealth;

  Rect get boundingBox {
    return Rect.fromLTWH(position.x, position.y, 16, 16);
  }

  EnemyTank move(double deltaTime) {
    final displacement = type.speed * deltaTime;
    final delta = direction.delta;
    final newPosition = Position(
      x: position.x + delta.x * displacement,
      y: position.y + delta.y * displacement,
    );

    return copyWith(position: newPosition);
  }

  EnemyTank changeDirection(Direction newDirection, double gameTime) {
    return copyWith(
      direction: newDirection,
      lastDirectionChange: gameTime,
    );
  }

  EnemyTank takeDamage({int damage = 1}) {
    return copyWith(health: (health - damage).clamp(0, type.maxHealth));
  }

  bool get isDead => health <= 0;

  Color get currentColor {
    if (type != EnemyType.armor) return type.color;

    switch (health) {
      case 4:
        return RetroTanksColors.enemyArmor; // Purple
      case 3:
        return RetroTanksColors.enemyFast; // Green
      case 2:
        return RetroTanksColors.playerTank; // Yellow
      case 1:
        return RetroTanksColors.enemyBasic; // Gray
      default:
        return RetroTanksColors.enemyBasic;
    }
  }

  @override
  List<Object?> get props => [
        id,
        position,
        direction,
        type,
        health,
        dropsPowerUp,
        lastShotTime,
        lastDirectionChange,
      ];

  EnemyTank copyWith({
    String? id,
    Position? position,
    Direction? direction,
    EnemyType? type,
    int? health,
    bool? dropsPowerUp,
    double? lastShotTime,
    double? lastDirectionChange,
  }) {
    return EnemyTank(
      id: id ?? this.id,
      position: position ?? this.position,
      direction: direction ?? this.direction,
      type: type ?? this.type,
      health: health ?? this.health,
      dropsPowerUp: dropsPowerUp ?? this.dropsPowerUp,
      lastShotTime: lastShotTime ?? this.lastShotTime,
      lastDirectionChange: lastDirectionChange ?? this.lastDirectionChange,
    );
  }
}


