import 'package:flutter/material.dart';
import 'package:retro_arcade_collection/core/constants/retro_tanks_colors.dart';

enum EnemyType {
  basic,
  fast,
  power,
  armor;

  double get speed {
    switch (this) {
      case EnemyType.basic:
        return 16.0; // 1 tile/second
      case EnemyType.fast:
        return 48.0; // 3 tiles/second
      case EnemyType.power:
        return 16.0;
      case EnemyType.armor:
        return 16.0;
    }
  }

  int get maxHealth {
    switch (this) {
      case EnemyType.armor:
        return 4;
      default:
        return 1;
    }
  }

  bool get canDestroySteel {
    return this == EnemyType.power;
  }

  Color get color => RetroTanksColors.getColorForEnemy(this);

  int get points {
    switch (this) {
      case EnemyType.basic:
        return 100;
      case EnemyType.fast:
        return 200;
      case EnemyType.power:
        return 300;
      case EnemyType.armor:
        return 400;
    }
  }
}



