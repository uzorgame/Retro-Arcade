import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:retro_arcade_collection/navigation/app_router.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _blinkController;
  late Animation<double> _blinkAnimation;
  late AnimationController _tankMoveController;
  late Animation<double> _tankAnimation;

  final List<_GameMenuItem> _menuItems = [
    _GameMenuItem(
      title: 'Blocks',
      route: AppRouter.tetris,
      tankSprite: 'assets/retro_tanks/sprites/tank_green1.png',
    ),
    _GameMenuItem(
      title: 'Retro Tanks',
      route: AppRouter.tankBattle,
      tankSprite: 'assets/retro_tanks/sprites/tank1.png',
    ),
  ];

  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);

    _blinkAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(_blinkController);

    _tankMoveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _tankAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _tankMoveController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _blinkController.dispose();
    _tankMoveController.dispose();
    super.dispose();
  }

  void _selectGame(int index) {
    if (index != _selectedIndex) {
      setState(() {
        _selectedIndex = index;
      });
      _tankMoveController.forward(from: 0);
    }
  }

  void _launchGame() {
    context.go(_menuItems[_selectedIndex].route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [

            _buildTopBar(),

            const Spacer(flex: 2),

            _buildLogo(),

            const Spacer(flex: 1),

            _buildDecorativeTanks(),

            const SizedBox(height: 40),

            _buildMenuItems(),

            const Spacer(flex: 2),

            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [

          _buildRetroIconButton(
            icon: Icons.settings,
            onPressed: () => context.go('/settings'),
          ),
        ],
      ),
    );
  }

  Widget _buildRetroIconButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        splashColor: const Color(0xFFB85C38).withOpacity(0.3),
        highlightColor: const Color(0xFFB85C38).withOpacity(0.1),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFF636363),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(
            icon,
            color: const Color(0xFFB0B0B0),
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [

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
            'ARCADE',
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
      ],
    );
  }

  Widget _buildDecorativeTanks() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildTankSprite('assets/retro_tanks/sprites/tank_green1.png'),
        const SizedBox(width: 20),
        _buildTankSprite('assets/retro_tanks/sprites/tank1.png'),
        const SizedBox(width: 20),
        _buildTankSprite('assets/retro_tanks/sprites/tank_silver1.png'),
        const SizedBox(width: 20),
        _buildTankSprite('assets/retro_tanks/sprites/tank_aqua1.png'),
      ],
    );
  }

  Widget _buildTankSprite(String assetPath) {
    return SizedBox(
      width: 36,
      height: 36,
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.none,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFF5EA77B),
              borderRadius: BorderRadius.circular(4),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuItems() {
    return Column(
      children: List.generate(_menuItems.length, (index) {
        return _buildMenuItem(index);
      }),
    );
  }

  Widget _buildMenuItem(int index) {
    final item = _menuItems[index];
    final isSelected = index == _selectedIndex;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          _selectGame(index);
          _launchGame();
        },
        onHover: (hovering) {
          if (hovering) _selectGame(index);
        },
        splashColor: const Color(0xFFB85C38).withOpacity(0.3),
        highlightColor: Colors.white12,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: Stack(
            children: [
              // Танк слева
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Center(
                  child: AnimatedBuilder(
                    animation: _blinkAnimation,
                    builder: (context, child) {
                      return Opacity(
                        opacity: isSelected ? _blinkAnimation.value : 0,
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Transform.rotate(
                            angle: -1.5708, // Поворот вправо (дуло смотрит вправо, -90°)
                            child: Image.asset(
                              item.tankSprite,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.none,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.play_arrow,
                                  color: Color(0xFF5EA77B),
                                  size: 28,
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Текст по центру экрана
              Center(
                child: Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : const Color(0xFF808080),
                    fontFamily: 'monospace',
                    letterSpacing: 3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(8, (index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: Image.asset(
                    'assets/retro_tanks/sprites/brick.png',
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.none,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFF8B4513),
                      );
                    },
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          const Text(
            'RETRO ARCADE',
            style: TextStyle(
              color: Color(0xFF636363),
              fontSize: 12,
              fontFamily: 'monospace',
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _GameMenuItem {
  final String title;
  final String route;
  final String tankSprite;

  _GameMenuItem({
    required this.title,
    required this.route,
    required this.tankSprite,
  });
}
