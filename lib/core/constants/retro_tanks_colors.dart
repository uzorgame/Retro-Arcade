import 'package:flutter/material.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/tile_type.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/enemy_type.dart';
import 'package:retro_arcade_collection/features/retro_tanks_modern/domain/entities/power_up_type.dart';

class RetroTanksColors {

  static const Color background = Color(0xFF000000); // Black
  static const Color mapBackground = Color(0xFF636363); // Gray

  static const Color brick = Color(0xFFa85544); // Brown/Red brick
  static const Color steel = Color(0xFFbdbdbd); // Light gray steel
  static const Color water = Color(0xFF0080ed); // Blue water
  static const Color forest = Color(0xFF00a800); // Green forest
  static const Color ice = Color(0xFFe0e0e0); // White/light gray ice

  static const Color playerTank = Color(0xFFe7b008); // Yellow/Gold
  static const Color enemyBasic = Color(0xFFa8a8a8); // Gray
  static const Color enemyFast = Color(0xFF00a800); // Green
  static const Color enemyPower = Color(0xFFd82800); // Red
  static const Color enemyArmor = Color(0xFF6844fc); // Purple

  static const Color baseAlive = Color(0xFFe7b008); // Yellow eagle
  static const Color baseDead = Color(0xFFa85544); // Red destroyed

  static const Color playerBullet = Color(0xFFffffff); // White
  static const Color enemyBullet = Color(0xFFe7b008); // Yellow

  static const Color powerUpStar = Color(0xFFe7b008); // Yellow star
  static const Color powerUpHelmet = Color(0xFF00a800); // Green helmet
  static const Color powerUpClock = Color(0xFF0080ed); // Blue clock
  static const Color powerUpShovel = Color(0xFFa85544); // Brown shovel
  static const Color powerUpGrenade = Color(0xFFd82800); // Red grenade
  static const Color powerUpTank = Color(0xFFe7b008); // Yellow tank (life)

  static const Color hudText = Color(0xFFffffff); // White
  static const Color hudBackground = Color(0xFF000000); // Black
  static const Color hudBorder = Color(0xFFa8a8a8); // Gray

  static Color getColorForTile(TileType type) {
    switch (type) {
      case TileType.empty:
        return mapBackground;
      case TileType.brick:
        return brick;
      case TileType.steel:
        return steel;
      case TileType.water:
        return water;
      case TileType.forest:
        return forest;
      case TileType.ice:
        return ice;
      case TileType.base:
        return baseAlive;
      case TileType.baseDestroyed:
        return baseDead;
    }
  }

  static Color getColorForEnemy(EnemyType type) {
    switch (type) {
      case EnemyType.basic:
        return enemyBasic;
      case EnemyType.fast:
        return enemyFast;
      case EnemyType.power:
        return enemyPower;
      case EnemyType.armor:
        return enemyArmor;
    }
  }

  static Color getColorForPowerUp(PowerUpType type) {
    switch (type) {
      case PowerUpType.star:
        return powerUpStar;
      case PowerUpType.helmet:
        return powerUpHelmet;
      case PowerUpType.clock:
        return powerUpClock;
      case PowerUpType.shovel:
        return powerUpShovel;
      case PowerUpType.grenade:
        return powerUpGrenade;
      case PowerUpType.tank:
        return powerUpTank;
    }
  }
}



