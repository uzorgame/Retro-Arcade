import 'dart:math';
import 'package:equatable/equatable.dart';

class Position extends Equatable {
  final double x; // Pixel coordinates
  final double y;

  const Position({required this.x, required this.y});

  int get gridX => (x / 16).floor();
  int get gridY => (y / 16).floor();

  Position operator +(Position other) {
    return Position(x: x + other.x, y: y + other.y);
  }

  Position operator -(Position other) {
    return Position(x: x - other.x, y: y - other.y);
  }

  Position operator *(double scalar) {
    return Position(x: x * scalar, y: y * scalar);
  }

  double distanceTo(Position other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return sqrt(dx * dx + dy * dy);
  }

  Position toGrid() {
    return Position(x: gridX.toDouble(), y: gridY.toDouble());
  }

  Position fromGrid() {
    return Position(x: gridX * 16.0, y: gridY * 16.0);
  }

  @override
  List<Object?> get props => [x, y];

  Position copyWith({double? x, double? y}) {
    return Position(
      x: x ?? this.x,
      y: y ?? this.y,
    );
  }
}



