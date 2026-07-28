import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:retro_arcade_collection/features/blocks/gamer/gamer.dart';

const _retroGold = Color(0xFFFFD700);
const _retroBronze = Color(0xFFB85C38);
const _retroGray = Color(0xFF636363);
const _retroDarkGray = Color(0xFF2A2A2A);

class GameController extends StatelessWidget {
  const GameController({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SizedBox(
        height: 220,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(child: LeftController()),
            SizedBox(width: 16),
            DirectionController(),
            SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}

const Size directionButtonSize = Size(48, 48);
const Size systemButtonSize = Size(38, 38);
const double directionSpace = 4;

class DirectionController extends StatelessWidget {
  const DirectionController({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: directionButtonSize.width * 3 + directionSpace * 2,
      height: directionButtonSize.height * 3 + directionSpace * 2,
      child: Stack(
        children: <Widget>[

          Center(
            child: Container(
              width: directionButtonSize.width * 2.5,
              height: directionButtonSize.height * 2.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _retroDarkGray,
                border: Border.all(color: _retroGray, width: 2),
              ),
            ),
          ),

          Positioned(
            left: directionButtonSize.width + directionSpace,
            top: 0,
            child: _RetroDirectionButton(
              icon: Icons.rotate_right,
              onTap: () => Game.of(context).rotate(),
              size: directionButtonSize,
            ),
          ),

          Positioned(
            left: 0,
            top: directionButtonSize.height + directionSpace,
            child: _RetroDirectionButton(
              icon: Icons.keyboard_arrow_left,
              onTap: () => Game.of(context).left(),
              size: directionButtonSize,
            ),
          ),

          Positioned(
            left: directionButtonSize.width + directionSpace,
            top: directionButtonSize.height + directionSpace,
            child: Container(
              width: directionButtonSize.width,
              height: directionButtonSize.height,
              decoration: BoxDecoration(
                color: _retroDarkGray,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _retroGray, width: 1),
              ),
              child: const Icon(Icons.gamepad, color: _retroGray, size: 24),
            ),
          ),

          Positioned(
            right: 0,
            top: directionButtonSize.height + directionSpace,
            child: _RetroDirectionButton(
              icon: Icons.keyboard_arrow_right,
              onTap: () => Game.of(context).right(),
              size: directionButtonSize,
            ),
          ),

          Positioned(
            left: directionButtonSize.width + directionSpace,
            bottom: 0,
            child: _RetroDirectionButton(
              icon: Icons.keyboard_arrow_down,
              onTap: () => Game.of(context).down(),
              size: directionButtonSize,
              enableLongPress: true,
            ),
          ),
        ],
      ),
    );
  }
}

class SystemButtonGroup extends StatelessWidget {
  const SystemButtonGroup({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _RetroSystemButton(
          icon: Icons.volume_up,
          label: 'SOUND',
          color: const Color(0xFF2E7D32),
          onTap: () => Game.of(context).soundSwitch(),
        ),
        const SizedBox(width: 12),
        _RetroSystemButton(
          icon: Icons.pause,
          label: 'PAUSE',
          color: _retroBronze,
          onTap: () => Game.of(context).pauseOrResume(),
        ),
        const SizedBox(width: 12),
        _RetroSystemButton(
          icon: Icons.refresh,
          label: 'RESET',
          color: const Color(0xFFC62828),
          onTap: () => Game.of(context).reset(),
        ),
      ],
    );
  }
}

class DropButton extends StatelessWidget {
  const DropButton({super.key});

  @override
  Widget build(BuildContext context) {
    return _RetroActionButton(
      icon: Icons.arrow_downward,
      label: 'DROP',
      size: const Size(80, 80),
      onTap: () => Game.of(context).drop(),
    );
  }
}

class HomeButton extends StatelessWidget {
  const HomeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/'),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: _retroDarkGray,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _retroGray, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 4,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: const Icon(Icons.home, color: _retroGold, size: 24),
      ),
    );
  }
}

class LeftController extends StatelessWidget {
  const LeftController({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        SystemButtonGroup(),
        SizedBox(height: 20),
        DropButton(),
      ],
    );
  }
}

class _RetroDirectionButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Size size;
  final bool enableLongPress;

  const _RetroDirectionButton({
    required this.icon,
    required this.onTap,
    required this.size,
    this.enableLongPress = false,
  });

  @override
  State<_RetroDirectionButton> createState() => _RetroDirectionButtonState();
}

class _RetroDirectionButtonState extends State<_RetroDirectionButton> {
  bool _isPressed = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onTapDown() {
    setState(() => _isPressed = true);
    widget.onTap();
    
    if (widget.enableLongPress) {
      _timer = Timer.periodic(const Duration(milliseconds: 80), (_) {
        widget.onTap();
      });
    }
  }

  void _onTapUp() {
    setState(() => _isPressed = false);
    _timer?.cancel();
    _timer = null;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _onTapDown(),
      onTapUp: (_) => _onTapUp(),
      onTapCancel: _onTapUp,
      onPanEnd: (_) => _onTapUp(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 50),
        width: widget.size.width,
        height: widget.size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _isPressed
                ? [_retroGold.withOpacity(0.8), _retroBronze]
                : [_retroDarkGray, const Color(0xFF1A1A1A)],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isPressed ? _retroGold : _retroGray,
            width: 2,
          ),
          boxShadow: _isPressed
              ? [BoxShadow(color: _retroGold.withOpacity(0.5), blurRadius: 8, spreadRadius: 1)]
              : [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 4, offset: const Offset(2, 2))],
        ),
        child: Icon(
          widget.icon,
          color: _isPressed ? Colors.white : _retroGray,
          size: widget.size.width * 0.5,
        ),
      ),
    );
  }
}

class _RetroSystemButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _RetroSystemButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  State<_RetroSystemButton> createState() => _RetroSystemButtonState();
}

class _RetroSystemButtonState extends State<_RetroSystemButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 50),
            width: systemButtonSize.width,
            height: systemButtonSize.height,
            decoration: BoxDecoration(
              color: _isPressed ? widget.color : _retroDarkGray,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isPressed ? widget.color : _retroGray,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: _isPressed 
                      ? widget.color.withOpacity(0.5) 
                      : Colors.black.withOpacity(0.5),
                  blurRadius: _isPressed ? 8 : 4,
                  offset: Offset(_isPressed ? 0 : 2, _isPressed ? 0 : 2),
                ),
              ],
            ),
            child: Icon(
              widget.icon, 
              color: _isPressed ? Colors.white : _retroGray, 
              size: 18,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
            letterSpacing: 1,
            color: _retroGray,
          ),
        ),
      ],
    );
  }
}

class _RetroActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Size size;
  final VoidCallback onTap;

  const _RetroActionButton({
    required this.icon,
    required this.label,
    required this.size,
    required this.onTap,
  });

  @override
  State<_RetroActionButton> createState() => _RetroActionButtonState();
}

class _RetroActionButtonState extends State<_RetroActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) {
            setState(() => _isPressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _isPressed = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 50),
            width: widget.size.width,
            height: widget.size.height,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: _isPressed
                    ? [_retroGold, _retroBronze]
                    : [_retroDarkGray, const Color(0xFF1A1A1A)],
              ),
              border: Border.all(
                color: _isPressed ? _retroGold : _retroGray,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: _isPressed 
                      ? _retroGold.withOpacity(0.5) 
                      : Colors.black.withOpacity(0.5),
                  blurRadius: _isPressed ? 12 : 6,
                  offset: Offset(_isPressed ? 0 : 2, _isPressed ? 0 : 2),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.icon, 
                  color: _isPressed ? Colors.white : _retroGray, 
                  size: 28,
                ),
                Text(
                  widget.label,
                  style: TextStyle(
                    color: _isPressed ? Colors.white : _retroGray,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
