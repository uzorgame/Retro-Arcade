import 'package:flutter/material.dart';


class RetroTanksGameOverScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const RetroTanksGameOverScreen({
    super.key,
    required this.onComplete,
  });

  @override
  State<RetroTanksGameOverScreen> createState() => _RetroTanksGameOverScreenState();
}

class _RetroTanksGameOverScreenState extends State<RetroTanksGameOverScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  bool _showButtons = false;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _slideAnimation = Tween<double>(
      begin: 1.0, // Начинаем снизу
      end: 0.0,   // Заканчиваем в центре
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));
    
    _controller.forward().then((_) {

      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() => _showButtons = true);
        }
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.9),
      child: Stack(
        children: [

          AnimatedBuilder(
            animation: _slideAnimation,
            builder: (context, child) {
              final screenHeight = MediaQuery.of(context).size.height;
              final offset = _slideAnimation.value * screenHeight * 0.5;
              
              return Center(
                child: Transform.translate(
                  offset: Offset(0, offset),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      const Text(
                        'GAME',
                        style: TextStyle(
                          color: Color(0xFFD03030), // Красный как в оригинале
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                          letterSpacing: 8,
                        ),
                      ),

                      const Text(
                        'OVER',
                        style: TextStyle(
                          color: Color(0xFFD03030),
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                          letterSpacing: 8,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          if (_showButtons)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 160), // Место под GAME OVER
                  
                  const SizedBox(height: 60),
                  
                  _buildButton('CONTINUE', widget.onComplete),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildButton(String text, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.amber, width: 2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.amber,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}















