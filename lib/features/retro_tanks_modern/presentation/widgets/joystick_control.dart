import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:retro_arcade_collection/core/constants/app_colors.dart';
import 'package:retro_arcade_collection/core/constants/app_dimensions.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/direction.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/bloc/tank_game_bloc.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/bloc/tank_game_event.dart';

class JoystickControl extends StatelessWidget {
  const JoystickControl({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: AppColors.boardBackground.withOpacity(0.8),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.emptyCell,
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _DirectionButton(
            icon: Icons.arrow_upward,
            onPressed: () {
              context.read<TankGameBloc>().add(MoveTankEvent(Direction.up));
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _DirectionButton(
                icon: Icons.arrow_back,
                onPressed: () {
                  context.read<TankGameBloc>().add(MoveTankEvent(Direction.left));
                },
              ),
              const SizedBox(width: 40),
              _DirectionButton(
                icon: Icons.arrow_forward,
                onPressed: () {
                  context.read<TankGameBloc>().add(MoveTankEvent(Direction.right));
                },
              ),
            ],
          ),
          _DirectionButton(
            icon: Icons.arrow_downward,
            onPressed: () {
              context.read<TankGameBloc>().add(MoveTankEvent(Direction.down));
            },
          ),
        ],
      ),
    );
  }
}

class _DirectionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _DirectionButton({
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      margin: const EdgeInsets.all(2),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.emptyCell,
          foregroundColor: AppColors.textPrimary,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
          ),
        ),
        child: Icon(icon, size: 20),
      ),
    );
  }
}



