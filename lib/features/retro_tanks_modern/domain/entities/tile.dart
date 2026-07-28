import 'package:equatable/equatable.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/position.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/tile_type.dart';

class Tile extends Equatable {
  final Position gridPosition; // Grid coordinates (0-12, 0-12)
  final TileType type;
  final int health; // For brick (4 quadrants), armor tank

  const Tile({
    required this.gridPosition,
    required this.type,
    this.health = 1,
  });

  bool get isDestroyed => health <= 0;

  Tile takeDamage({int damage = 1}) {
    return copyWith(health: (health - damage).clamp(0, 4));
  }

  @override
  List<Object?> get props => [gridPosition, type, health];

  Tile copyWith({
    Position? gridPosition,
    TileType? type,
    int? health,
  }) {
    return Tile(
      gridPosition: gridPosition ?? this.gridPosition,
      type: type ?? this.type,
      health: health ?? this.health,
    );
  }
}



