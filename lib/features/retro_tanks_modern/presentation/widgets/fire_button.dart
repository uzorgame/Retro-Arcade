import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:retro_arcade_collection/core/constants/app_colors.dart';
import 'package:retro_arcade_collection/core/constants/app_dimensions.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/bloc/tank_game_bloc.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/bloc/tank_game_event.dart';

class FireButton extends StatelessWidget {
  const FireButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.8),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.error,
          width: 2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            context.read<TankGameBloc>().add(const ShootBulletEvent());
          },
          borderRadius: BorderRadius.circular(40),
          child: const Center(
            child: Icon(
              Icons.circle,
              color: AppColors.textPrimary,
              size: 40,
            ),
          ),
        ),
      ),
    );
  }
}



