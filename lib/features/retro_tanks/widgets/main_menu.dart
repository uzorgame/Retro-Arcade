import 'package:flutter/material.dart';

class RetroTanksMainMenu extends StatefulWidget {
  final VoidCallback onStartGame;
  final VoidCallback? onBack;

  const RetroTanksMainMenu({
    super.key,
    required this.onStartGame,
    this.onBack,
  });

  @override
  State<RetroTanksMainMenu> createState() => _RetroTanksMainMenuState();
}

class _RetroTanksMainMenuState extends State<RetroTanksMainMenu> with TickerProviderStateMixin {
  late AnimationController _blinkController;
  late Animation<double> _blinkAnimation;

  @override
  void initState() {
    super.initState();

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
    
    _blinkAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(_blinkController);
  }

  @override
  void dispose() {
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: SafeArea(
        child: Stack(
          children: [
            // Centered content for landscape orientation
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLogo(),
                  const SizedBox(height: 48),
                  _buildMenuItem(),
                ],
              ),
            ),
            // Back button in top-left corner
            if (widget.onBack != null)
              Positioned(
                top: 16,
                left: 16,
                child: IconButton(
                  onPressed: widget.onBack,
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        // Title in Retro Arcade style
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFD700),
              Color(0xFFB85C38),
              Color(0xFF8B4513),
            ],
          ).createShader(bounds),
          child: const Text(
            'RETRO',
            style: TextStyle(
              fontSize: 52,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'monospace',
              letterSpacing: 12,
              shadows: [
                Shadow(
                  color: Color(0xFF8B4513),
                  offset: Offset(3, 3),
                  blurRadius: 0,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFD700),
              Color(0xFFB85C38),
              Color(0xFF8B4513),
            ],
          ).createShader(bounds),
          child: const Text(
            'TANKS',
            style: TextStyle(
              fontSize: 52,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'monospace',
              letterSpacing: 8,
              shadows: [
                Shadow(
                  color: Color(0xFF8B4513),
                  offset: Offset(3, 3),
                  blurRadius: 0,
                ),
              ],
            ),
          ),
        ),
        
        const SizedBox(height: 48),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildTankSprite('assets/retro_tanks/sprites/tank_green1.png'),
            const SizedBox(width: 16),
            _buildTankSprite('assets/retro_tanks/sprites/tank1.png'),
            const SizedBox(width: 16),
            _buildTankSprite('assets/retro_tanks/sprites/tank_silver1.png'),
          ],
        ),
      ],
    );
  }

  Widget _buildTankSprite(String assetPath) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.none,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey.shade800,
          );
        },
      ),
    );
  }

  Widget _buildMenuItem() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          print('1 PLAYER tapped!'); // Debug
          widget.onStartGame();
        },
        splashColor: Colors.white24,
        highlightColor: Colors.white12,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: AnimatedBuilder(
            animation: _blinkAnimation,
            builder: (context, child) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Opacity(
                    opacity: _blinkAnimation.value,
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: Transform.rotate(
                        angle: 0, // Поворот вправо (дуло смотрит вправо на текст)
                        child: Image.asset(
                          'assets/retro_tanks/sprites/tank1.png',
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.none,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF5EA77B),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(
                                Icons.arrow_right,
                                color: Colors.white,
                                size: 20,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 16),

                  const Text(
                    'Play',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'monospace',
                      letterSpacing: 2,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class TankCursorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF5EA77B)
      ..style = PaintingStyle.fill;
    
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.2, size.height * 0.3, size.width * 0.6, size.height * 0.5),
      paint,
    );
    
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.6, size.height * 0.45, size.width * 0.4, size.height * 0.1),
      paint,
    );
    
    paint.color = const Color(0xFF0D472F);
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.15, size.height * 0.2, size.width * 0.7, size.height * 0.15),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.15, size.height * 0.75, size.width * 0.7, size.height * 0.15),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
