import 'dart:math';
import 'package:equatable/equatable.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/position.dart';

enum Direction {
  up,
  down,
  left,
  right;

  Position get delta {
    switch (this) {
      case Direction.up:
        return const Position(x: 0.0, y: -1.0);
      case Direction.down:
        return const Position(x: 0.0, y: 1.0);
      case Direction.left:
        return const Position(x: -1.0, y: 0.0);
      case Direction.right:
        return const Position(x: 1.0, y: 0.0);
    }
  }

  Direction get opposite {
    switch (this) {
      case Direction.up:
        return Direction.down;
      case Direction.down:
        return Direction.up;
      case Direction.left:
        return Direction.right;
      case Direction.right:
        return Direction.left;
    }
  }

  double get angle {
    switch (this) {
      case Direction.up:
        return 0;
      case Direction.right:
        return pi / 2;
      case Direction.down:
        return pi;
      case Direction.left:
        return 3 * pi / 2;
    }
  }

  bool isOpposite(Direction other) {
    return opposite == other;
  }
}

