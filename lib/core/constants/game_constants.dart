import 'package:retro_arcade_collection/core/constants/app_dimensions.dart';

class GameConstants {

  static const int initialDropSpeed = 1000; // milliseconds
  static const int speedIncreaseInterval = 10; // lines cleared
  static const int speedDecreaseAmount = 50; // milliseconds

  static const int singleLineScore = 100;
  static const int doubleLineScore = 300;
  static const int tripleLineScore = 500;
  static const int fourLinesScore = 800;
  static const int softDropScore = 1; // per cell
  static const int hardDropScore = 2; // per cell

  static const int boardWidth = 10;
  static const int boardHeight = 20;

  static const int previewBlocksCount = 3;

  static const int maxLevel = 20;
}

