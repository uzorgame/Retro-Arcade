import 'package:equatable/equatable.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/game_state.dart' as domain;

class TankGameState extends Equatable {
  final domain.TankGameState gameState;

  const TankGameState({required this.gameState});

  @override
  List<Object?> get props => [gameState];

  TankGameState copyWith({domain.TankGameState? gameState}) {
    return TankGameState(
      gameState: gameState ?? this.gameState,
    );
  }
}



