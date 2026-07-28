import 'package:flutter/material.dart';

/// Widget that renders pixelated text using brick sprites
class PixelatedTitle extends StatelessWidget {
  final String text;
  final double brickSize;
  final double scale;
  final double verticalOffset;

  const PixelatedTitle({
    super.key,
    required this.text,
    this.brickSize = 4.0,
    this.scale = 1.0,
    this.verticalOffset = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: PixelatedTitlePainter(
        text: text,
        brickSize: brickSize,
        scale: scale,
        verticalOffset: verticalOffset,
      ),
      size: Size.infinite,
    );
  }
}

class PixelatedTitlePainter extends CustomPainter {
  final String text;
  final double brickSize;
  final double scale;
  final double verticalOffset;

  PixelatedTitlePainter({
    required this.text,
    required this.brickSize,
    required this.scale,
    this.verticalOffset = 0.0,
  });

  // Pixel font patterns for each letter (5x7 grid)
  static const Map<String, List<List<bool>>> _pixelFont = {
    'R': [
      [true, true, true, true, false],
      [true, false, false, false, true],
      [true, false, false, false, true],
      [true, true, true, true, false],
      [true, false, true, false, false],
      [true, false, false, true, false],
      [true, false, false, false, true],
    ],
    'E': [
      [true, true, true, true, true],
      [true, false, false, false, false],
      [true, false, false, false, false],
      [true, true, true, true, false],
      [true, false, false, false, false],
      [true, false, false, false, false],
      [true, true, true, true, true],
    ],
    'T': [
      [true, true, true, true, true],
      [false, false, true, false, false],
      [false, false, true, false, false],
      [false, false, true, false, false],
      [false, false, true, false, false],
      [false, false, true, false, false],
      [false, false, true, false, false],
    ],
    'O': [
      [false, true, true, true, false],
      [true, false, false, false, true],
      [true, false, false, false, true],
      [true, false, false, false, true],
      [true, false, false, false, true],
      [true, false, false, false, true],
      [false, true, true, true, false],
    ],
    'A': [
      [false, true, true, true, false],
      [true, false, false, false, true],
      [true, false, false, false, true],
      [true, true, true, true, true],
      [true, false, false, false, true],
      [true, false, false, false, true],
      [true, false, false, false, true],
    ],
    'N': [
      [true, false, false, false, true],
      [true, true, false, false, true],
      [true, false, true, false, true],
      [true, false, false, true, true],
      [true, false, false, false, true],
      [true, false, false, false, true],
      [true, false, false, false, true],
    ],
    'K': [
      [true, false, false, false, true],
      [true, false, false, true, false],
      [true, false, true, false, false],
      [true, true, false, false, false],
      [true, false, true, false, false],
      [true, false, false, true, false],
      [true, false, false, false, true],
    ],
    'S': [
      [false, true, true, true, true],
      [true, false, false, false, false],
      [true, false, false, false, false],
      [false, true, true, true, false],
      [false, false, false, false, true],
      [false, false, false, false, true],
      [true, true, true, true, false],
    ],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final scaledBrickSize = brickSize * scale;
    final letterWidth = 5 * scaledBrickSize;
    final letterHeight = 7 * scaledBrickSize;
    final letterSpacing = scaledBrickSize;
    final wordSpacing = scaledBrickSize * 2;

    // Calculate total width of text
    double totalWidth = 0;
    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      if (char == ' ') {
        totalWidth += wordSpacing;
      } else if (_pixelFont.containsKey(char.toUpperCase())) {
        totalWidth += letterWidth;
        if (i < text.length - 1 && text[i + 1] != ' ') {
          totalWidth += letterSpacing;
        }
      }
    }

    // Center the text
    double xOffset = (size.width - totalWidth) / 2;
    final yOffset = (size.height - letterHeight) / 2 + verticalOffset;

    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      
      if (char == ' ') {
        xOffset += wordSpacing;
        continue;
      }

      final pattern = _pixelFont[char.toUpperCase()];
      if (pattern == null) continue;

      // Draw letter using bricks
      for (int row = 0; row < pattern.length; row++) {
        for (int col = 0; col < pattern[row].length; col++) {
          if (pattern[row][col]) {
            _drawBrick(
              canvas,
              xOffset + col * scaledBrickSize,
              yOffset + row * scaledBrickSize,
              scaledBrickSize,
            );
          }
        }
      }

      xOffset += letterWidth + letterSpacing;
    }
  }

  void _drawBrick(Canvas canvas, double x, double y, double size) {
    // Brick color (red - matching old title style)
    final brickColor = const Color(0xFFDC143C);
    // Mortar color (darker red)
    final mortarColor = const Color(0xFF8B0000);

    // Draw mortar background
    final mortarPaint = Paint()..color = mortarColor;
    canvas.drawRect(
      Rect.fromLTWH(x, y, size, size),
      mortarPaint,
    );

    // Draw brick pattern
    final brickPaint = Paint()..color = brickColor;
    
    // Top half of brick
    canvas.drawRect(
      Rect.fromLTWH(x + 1, y + 1, size - 2, size / 2 - 1),
      brickPaint,
    );
    
    // Bottom left quarter
    canvas.drawRect(
      Rect.fromLTWH(x + 1, y + size / 2 + 1, size / 2 - 1, size / 2 - 2),
      brickPaint,
    );
    
    // Bottom right quarter
    canvas.drawRect(
      Rect.fromLTWH(x + size / 2 + 1, y + size / 2 + 1, size / 2 - 2, size / 2 - 2),
      brickPaint,
    );
  }

  @override
  bool shouldRepaint(covariant PixelatedTitlePainter oldDelegate) {
    return oldDelegate.text != text ||
        oldDelegate.brickSize != brickSize ||
        oldDelegate.scale != scale ||
        oldDelegate.verticalOffset != verticalOffset;
  }
}

