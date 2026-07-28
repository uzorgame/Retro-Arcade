import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:retro_arcade_collection/core/constants/app_colors.dart';
import 'package:retro_arcade_collection/core/constants/app_dimensions.dart';
import 'package:retro_arcade_collection/injection/injection_container.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/repositories/tank_repository.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/data/repositories/level_repository_impl.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/bloc/tank_game_bloc.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/bloc/tank_game_event.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/bloc/tank_game_state.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/widgets/game_map.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/widgets/hud_overlay.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/widgets/joystick_control.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/presentation/widgets/fire_button.dart';

class TankGamePage extends StatelessWidget {
  final int levelNumber;

  const TankGamePage({
    super.key,
    this.levelNumber = 1,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TankGameBloc(
        repository: getIt<TankRepository>(),
        levelRepository: LevelRepositoryImpl(),
      )..add(StartGameEvent(levelNumber: levelNumber)),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Stack(
            children: [

              const Center(
                child: GameMap(),
              ),

              const HUDOverlay(),

              Positioned(
                bottom: AppDimensions.spacingM,
                left: AppDimensions.spacingM,
                child: const JoystickControl(),
              ),
              Positioned(
                bottom: AppDimensions.spacingM,
                right: AppDimensions.spacingM,
                child: const FireButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

