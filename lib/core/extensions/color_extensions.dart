import 'package:flutter/material.dart';

extension ColorExtensions on Color {

  Color lighten([double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1, 'Amount must be between 0 and 1');
    
    final hsl = HSLColor.fromColor(this);
    final lightness = (hsl.lightness + amount).clamp(0.0, 1.0);
    
    return hsl.withLightness(lightness).toColor();
  }

  Color darken([double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1, 'Amount must be between 0 and 1');
    
    final hsl = HSLColor.fromColor(this);
    final lightness = (hsl.lightness - amount).clamp(0.0, 1.0);
    
    return hsl.withLightness(lightness).toColor();
  }

  Color withOpacity(double opacity) {
    assert(opacity >= 0 && opacity <= 1, 'Opacity must be between 0 and 1');
    return withAlpha((opacity * 255).round());
  }

  Color blend(Color other, double ratio) {
    assert(ratio >= 0 && ratio <= 1, 'Ratio must be between 0 and 1');
    
    return Color.fromARGB(
      255,
      (red + (other.red - red) * ratio).round(),
      (green + (other.green - green) * ratio).round(),
      (blue + (other.blue - blue) * ratio).round(),
    );
  }

  Color getContrasting() {

    final luminance = (0.299 * red + 0.587 * green + 0.114 * blue) / 255;
    return luminance > 0.5 ? Colors.black : Colors.white;
  }
}



