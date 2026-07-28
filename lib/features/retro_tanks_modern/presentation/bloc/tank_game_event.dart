import 'package:equatable/equatable.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/direction.dart';

abstract class TankGameEvent extends Equatable {
  const TankGameEvent();

  @override
  List<Object?> get props => [];
}

class StartGameEvent extends TankGameEvent {
  final int levelNumber;
  const StartGameEvent({this.levelNumber = 1});

  @override
  List<Object?> get props => [levelNumber];
}

class MoveTankEvent extends TankGameEvent {
  final Direction direction;
  const MoveTankEvent(this.direction);

  @override
  List<Object?> get props => [direction];
}

class StopTankEvent extends TankGameEvent {
  const StopTankEvent();
}

class ShootBulletEvent extends TankGameEvent {
  const ShootBulletEvent();
}

class GameTickEvent extends TankGameEvent {
  final double deltaTime;
  const GameTickEvent(this.deltaTime);

  @override
  List<Object?> get props => [deltaTime];
}

class PauseGameEvent extends TankGameEvent {
  const PauseGameEvent();
}

class ResumeGameEvent extends TankGameEvent {
  const ResumeGameEvent();
}

class RestartGameEvent extends TankGameEvent {
  const RestartGameEvent();
}

class NextLevelEvent extends TankGameEvent {
  const NextLevelEvent();
}

class GameOverEvent extends TankGameEvent {
  const GameOverEvent();
}



