import 'dart:ui';
import 'package:equatable/equatable.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/position.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/power_up_type.dart';

class PowerUp extends Equatable {
  final String id;
  final Position gridPosition;
  final PowerUpType type;
  final double spawnTime;
  final double lifetime; // seconds

  const PowerUp({
    required this.id,
    required this.gridPosition,
    required this.type,
    required this.spawnTime,
    this.lifetime = 15.0,
  });

  Position get pixelPosition {
    return Position(
      x: gridPosition.x * 16,
      y: gridPosition.y * 16,
    );
  }

  Rect get boundingBox {
    return Rect.fromLTWH(
      gridPosition.x * 16,
      gridPosition.y * 16,
      16,
      16,
    );
  }

  bool isExpired(double currentTime) {
    return (currentTime - spawnTime) > lifetime;
  }

  bool shouldBlink(double currentTime) {

    final timeLeft = lifetime - (currentTime - spawnTime);
    return timeLeft <= 5.0 && ((currentTime * 4).floor() % 2 == 0);
  }

  @override
  List<Object?> get props => [id, gridPosition, type, spawnTime, lifetime];

  PowerUp copyWith({
    String? id,
    Position? gridPosition,
    PowerUpType? type,
    double? spawnTime,
    double? lifetime,
  }) {
    return PowerUp(
      id: id ?? this.id,
      gridPosition: gridPosition ?? this.gridPosition,
      type: type ?? this.type,
      spawnTime: spawnTime ?? this.spawnTime,
      lifetime: lifetime ?? this.lifetime,
    );
  }
}



