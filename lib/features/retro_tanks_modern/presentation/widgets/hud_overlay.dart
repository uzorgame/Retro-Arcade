import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:retro_arcade_collection/core/constants/retro_tanks_colors.dart';
import 'package:retro_arcade_collection/core/constants/app_dimensions.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/bloc/tank_game_bloc.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/bloc/tank_game_state.dart';

class HUDOverlay extends StatelessWidget {
  const HUDOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TankGameBloc, TankGameState>(
      builder: (context, state) {
        return Positioned(
          top: AppDimensions.spacingM,
          left: AppDimensions.spacingM,
          right: AppDimensions.spacingM,
          child: Container(
            padding: const EdgeInsets.all(AppDimensions.spacingS),
            decoration: BoxDecoration(
              color: RetroTanksColors.hudBackground.withOpacity(0.8),
              border: Border.all(
                color: RetroTanksColors.hudBorder,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _HUDItem(
                  label: 'Score',
                  value: state.gameState.score.toString(),
                ),
                _HUDItem(
                  label: 'Lives',
                  value: state.gameState.playerLives.toString(),
                ),
                _HUDItem(
                  label: 'Level',
                  value: state.gameState.currentLevel.levelNumber.toString(),
                ),
                _HUDItem(
                  label: 'Enemies',
                  value: state.gameState.enemiesRemaining.toString(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HUDItem extends StatelessWidget {
  final String label;
  final String value;

  const _HUDItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: RetroTanksColors.hudText,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: RetroTanksColors.hudText,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}



