import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:retro_arcade_collection/core/constants/retro_tanks_colors.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/bloc/tank_game_bloc.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/bloc/tank_game_state.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/widgets/tank_painter.dart';

class GameMap extends StatelessWidget {
  const GameMap({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TankGameBloc, TankGameState>(
      builder: (context, state) {
        return Container(
          width: 208,
          height: 208,
          decoration: BoxDecoration(
            color: RetroTanksColors.mapBackground,
            border: Border.all(
              color: RetroTanksColors.hudBorder,
              width: 2,
            ),
          ),
          child: CustomPaint(
            painter: TankPainter(gameState: state.gameState),
          ),
        );
      },
    );
  }
}



