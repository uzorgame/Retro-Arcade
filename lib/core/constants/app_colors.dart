import 'package:flutter/material.dart';

class AppColors {

  static const Color background = Color(0xFF1a1a2e);
  static const Color boardBackground = Color(0xFF16213e);
  static const Color emptyCell = Color(0xFF0f3460);

  static const Color filledCellStart = Color(0xFFe94560);
  static const Color filledCellEnd = Color(0xFF533483);

  static const Color textPrimary = Color(0xFFffffff);
  static const Color textSecondary = Color(0xFFa0a0a0);
  static const Color textAccent = Color(0xFFFFD700);

  static const Color primary = Color(0xFF3498DB);
  static const Color secondary = Color(0xFF95A5A6);
  static const Color success = Color(0xFF2ECC71);
  static const Color error = Color(0xFFE74C3C);
  static const Color warning = Color(0xFFF39C12);
  static const Color surface = Color(0xFF16213e);

  static Color getBlockPreviewColor() {
    return filledCellStart.withOpacity(0.5);
  }
}


