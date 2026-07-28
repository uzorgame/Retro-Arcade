import 'package:flutter/material.dart';
import '../game/game_state.dart';

class RetroTanksGameControls extends StatelessWidget {
  final Function(Direction) onDirectionChanged;
  final VoidCallback onDirectionReleased;
  final VoidCallback onFire;
  final VoidCallback onPause;

  const RetroTanksGameControls({
    super.key,
    required this.onDirectionChanged,
    required this.onDirectionReleased,
    required this.onFire,
    required this.onPause,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 20,
          bottom: 20,
          child: RetroTanksDPad(
            onDirectionChanged: onDirectionChanged,
            onDirectionReleased: onDirectionReleased,
          ),
        ),
        Positioned(
          right: 20,
          bottom: 20,
          child: RetroTanksActionButtons(onFire: onFire, onPause: onPause),
        ),
        Positioned(
          right: 20,
          top: 20,
          child: RetroTanksPauseButton(onPause: onPause),
        ),
      ],
    );
  }
}

class RetroTanksDPad extends StatefulWidget {
  final Function(Direction) onDirectionChanged;
  final VoidCallback onDirectionReleased;

  const RetroTanksDPad({
    super.key,
    required this.onDirectionChanged,
    required this.onDirectionReleased,
  });

  @override
  State<RetroTanksDPad> createState() => _RetroTanksDPadState();
}

class _RetroTanksDPadState extends State<RetroTanksDPad> {
  Direction? _currentDirection;

  void _handleDirection(Direction direction) {
    if (_currentDirection != direction) {
      _currentDirection = direction;
      widget.onDirectionChanged(direction);
    }
  }

  void _handleRelease() {
    _currentDirection = null;
    widget.onDirectionReleased();
  }

  @override
  Widget build(BuildContext context) {
    const double buttonSize = 48;
    const double spacing = 2;
    
    return SizedBox(
      width: buttonSize * 3 + spacing * 2,
      height: buttonSize * 3 + spacing * 2,
      child: Stack(
        children: [

          Center(
            child: Container(
              width: buttonSize * 2.5,
              height: buttonSize * 2.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withOpacity(0.5),
                border: Border.all(color: Colors.grey.shade700, width: 2),
              ),
            ),
          ),

          Positioned(
            left: buttonSize + spacing,
            top: 0,
            child: _DirectionButton(
              direction: Direction.up,
              icon: Icons.keyboard_arrow_up,
              isActive: _currentDirection == Direction.up,
              onPressed: () => _handleDirection(Direction.up),
              onReleased: _handleRelease,
              size: buttonSize,
            ),
          ),

          Positioned(
            left: 0,
            top: buttonSize + spacing,
            child: _DirectionButton(
              direction: Direction.left,
              icon: Icons.keyboard_arrow_left,
              isActive: _currentDirection == Direction.left,
              onPressed: () => _handleDirection(Direction.left),
              onReleased: _handleRelease,
              size: buttonSize,
            ),
          ),

          Positioned(
            left: buttonSize + spacing,
            top: buttonSize + spacing,
            child: Container(
              width: buttonSize,
              height: buttonSize,
              decoration: BoxDecoration(
                color: Colors.grey.shade800,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.gamepad, color: Colors.grey, size: 20),
            ),
          ),

          Positioned(
            right: 0,
            top: buttonSize + spacing,
            child: _DirectionButton(
              direction: Direction.right,
              icon: Icons.keyboard_arrow_right,
              isActive: _currentDirection == Direction.right,
              onPressed: () => _handleDirection(Direction.right),
              onReleased: _handleRelease,
              size: buttonSize,
            ),
          ),

          Positioned(
            left: buttonSize + spacing,
            bottom: 0,
            child: _DirectionButton(
              direction: Direction.down,
              icon: Icons.keyboard_arrow_down,
              isActive: _currentDirection == Direction.down,
              onPressed: () => _handleDirection(Direction.down),
              onReleased: _handleRelease,
              size: buttonSize,
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectionButton extends StatelessWidget {
  final Direction direction;
  final IconData icon;
  final bool isActive;
  final VoidCallback onPressed;
  final VoidCallback onReleased;
  final double size;

  const _DirectionButton({
    required this.direction,
    required this.icon,
    required this.isActive,
    required this.onPressed,
    required this.onReleased,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => onPressed(),
      onTapUp: (_) => onReleased(),
      onTapCancel: onReleased,
      onPanEnd: (_) => onReleased(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isActive
                ? [Colors.amber.shade600, Colors.amber.shade800]
                : [Colors.grey.shade700, Colors.grey.shade900],
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? Colors.amber : Colors.grey.shade600,
            width: 2,
          ),
          boxShadow: isActive
              ? [BoxShadow(color: Colors.amber.withOpacity(0.5), blurRadius: 8)]
              : null,
        ),
        child: Icon(icon, color: isActive ? Colors.white : Colors.grey.shade400, size: size * 0.6),
      ),
    );
  }
}

class RetroTanksActionButtons extends StatefulWidget {
  final VoidCallback onFire;
  final VoidCallback onPause;

  const RetroTanksActionButtons({
    super.key,
    required this.onFire,
    required this.onPause,
  });

  @override
  State<RetroTanksActionButtons> createState() => _RetroTanksActionButtonsState();
}

class _RetroTanksActionButtonsState extends State<RetroTanksActionButtons> {
  bool _isFirePressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isFirePressed = true);
        widget.onFire();
      },
      onTapUp: (_) => setState(() => _isFirePressed = false),
      onTapCancel: () => setState(() => _isFirePressed = false),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: _isFirePressed
                ? [Colors.red.shade400, Colors.red.shade800]
                : [Colors.red.shade600, Colors.red.shade900],
          ),
          border: Border.all(color: Colors.red.shade400, width: 3),
          boxShadow: _isFirePressed
              ? [BoxShadow(color: Colors.red.withOpacity(0.6), blurRadius: 15)]
              : null,
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_fire_department, color: Colors.orange, size: 28),
            Text('FIRE', style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class RetroTanksPauseButton extends StatelessWidget {
  final VoidCallback onPause;

  const RetroTanksPauseButton({super.key, required this.onPause});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPause,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.grey.shade800,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade600, width: 2),
        ),
        child: const Icon(Icons.pause, color: Colors.white, size: 24),
      ),
    );
  }
}
