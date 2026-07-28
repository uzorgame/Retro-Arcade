import 'package:flutter/material.dart';
import 'package:retro_arcade_collection/core/constants/retro_tanks_colors.dart';

enum PowerUpType {
  star, // Weapon upgrade
  helmet, // Shield
  clock, // Freeze enemies
  shovel, // Fortify base
  grenade, // Kill all enemies
  tank; // Extra life

  int get duration {
    switch (this) {
      case PowerUpType.helmet:
        return 10; // seconds
      case PowerUpType.clock:
        return 10;
      case PowerUpType.shovel:
        return 20;
      default:
        return 0; // Instant effect
    }
  }

  Color get color => RetroTanksColors.getColorForPowerUp(this);

  int get points => 500;
}



