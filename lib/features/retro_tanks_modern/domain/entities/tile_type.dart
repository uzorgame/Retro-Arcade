import 'package:flutter/material.dart';
import 'package:retro_arcade_collection/core/constants/retro_tanks_colors.dart';

enum TileType {
  empty,
  brick,
  steel,
  water,
  forest,
  ice,
  base,
  baseDestroyed;

  bool get isPassable {
    switch (this) {
      case TileType.empty:
      case TileType.forest:
      case TileType.ice:
        return true;
      default:
        return false;
    }
  }

  bool get isDestructible {
    return this == TileType.brick;
  }

  bool get blocksBullets {
    switch (this) {
      case TileType.brick:
      case TileType.steel:
      case TileType.base:
        return true;
      default:
        return false;
    }
  }

  Color get color => RetroTanksColors.getColorForTile(this);
}



