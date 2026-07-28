import 'package:flutter/material.dart';
import 'package:retro_arcade_collection/features/blocks/panel/controller.dart';
import 'package:retro_arcade_collection/features/blocks/panel/screen.dart';

part 'page_land.dart';

const screenBorderWidth = 3.0;

const backgroundColor = Color(0xFF0A0A0A);
const retroGold = Color(0xFFFFD700);
const retroBronze = Color(0xFFB85C38);
const retroGray = Color(0xFF636363);

class PagePortrait extends StatelessWidget {
  const PagePortrait({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final screenW = size.width * 0.8;

    return SizedBox.expand(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1A1A1A),
              Color(0xFF0A0A0A),
              Color(0xFF0A0A0A),
            ],
          ),
        ),
        child: Padding(
          padding: MediaQuery.of(context).padding,
          child: Stack(
            children: [

              Positioned.fill(
                child: CustomPaint(
                  painter: _RetroGridPainter(),
                ),
              ),

              Column(
                children: <Widget>[
                  const Spacer(),
                  _ScreenDecoration(child: Screen(width: screenW)),
                  const Spacer(flex: 2),
                  const GameController(),
                ],
              ),

              const Positioned(
                top: 8,
                right: 8,
                child: HomeButton(),
              ),

              Positioned(
                top: 16,
                left: 16,
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [retroGold, retroBronze],
                  ).createShader(bounds),
                  child: const Text(
                    'Blocks',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'monospace',
                      letterSpacing: 4,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScreenDecoration extends StatelessWidget {
  final Widget child;

  const _ScreenDecoration({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: retroGray,
          width: 3,
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: retroBronze.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: 2),
          borderRadius: BorderRadius.circular(6),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Container(
            padding: const EdgeInsets.all(3),
            color: screenBackground,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _RetroGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = retroGray.withOpacity(0.05)
      ..strokeWidth = 1;

    const gridSize = 40.0;

    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
