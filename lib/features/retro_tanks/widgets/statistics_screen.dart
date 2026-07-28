import 'package:flutter/material.dart';
import '../game/game_state.dart';
import 'package:flame_audio/flame_audio.dart';


class StatisticsScreen extends StatefulWidget {
  final int level;
  final PlayerData playerData;
  final VoidCallback onComplete;

  const StatisticsScreen({
    super.key,
    required this.level,
    required this.playerData,
    required this.onComplete,
  });

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int _currentLine = 0;
  final int _totalLines = 4;

  int _displayCountA = 0;
  int _displayCountB = 0;
  int _displayCountC = 0;
  int _displayCountD = 0;
  
  bool _showTotal = false;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _startAnimation();
  }

  void _startAnimation() async {

    await Future.delayed(const Duration(milliseconds: 500));

    await _animateCount(
      EnemyType.typeA,
      widget.playerData.killCount[EnemyType.typeA] ?? 0,
      (count) => setState(() => _displayCountA = count),
    );
    setState(() => _currentLine = 1);

    await _animateCount(
      EnemyType.typeB,
      widget.playerData.killCount[EnemyType.typeB] ?? 0,
      (count) => setState(() => _displayCountB = count),
    );
    setState(() => _currentLine = 2);

    await _animateCount(
      EnemyType.typeC,
      widget.playerData.killCount[EnemyType.typeC] ?? 0,
      (count) => setState(() => _displayCountC = count),
    );
    setState(() => _currentLine = 3);

    await _animateCount(
      EnemyType.typeD,
      widget.playerData.killCount[EnemyType.typeD] ?? 0,
      (count) => setState(() => _displayCountD = count),
    );
    setState(() => _currentLine = 4);

    await Future.delayed(const Duration(milliseconds: 300));
    setState(() => _showTotal = true);

    await Future.delayed(const Duration(seconds: 2));
    
    if (!_completed) {
      _completed = true;
      widget.onComplete();
    }
  }

  Future<void> _animateCount(EnemyType type, int targetCount, Function(int) updateDisplay) async {
    for (int i = 0; i <= targetCount; i++) {
      updateDisplay(i);
      
      if (i < targetCount) {

        try {
          FlameAudio.play('retro_tanks/sounds/statistics_1.ogg', volume: 0.5);
        } catch (e) {

        }
      }
      
      await Future.delayed(const Duration(milliseconds: 150));
    }
  }

  int get _totalKills =>
      (widget.playerData.killCount[EnemyType.typeA] ?? 0) +
      (widget.playerData.killCount[EnemyType.typeB] ?? 0) +
      (widget.playerData.killCount[EnemyType.typeC] ?? 0) +
      (widget.playerData.killCount[EnemyType.typeD] ?? 0);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (!_completed) {
          _completed = true;
          widget.onComplete();
        }
      },
      child: Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const Text(
                'HI-SCORE',
                style: TextStyle(
                  color: Color(0xFFD03030), // Красный
                  fontSize: 20,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${widget.playerData.score}',
                style: const TextStyle(
                  color: Color(0xFFD0A030), // Оранжевый
                  fontSize: 20,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'STAGE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${widget.level}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),

              const Text(
                'I-PLAYER',
                style: TextStyle(
                  color: Color(0xFFD03030),
                  fontSize: 18,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 16),

              _buildCountLine('100 PTS', _displayCountA * 100, _displayCountA, _currentLine >= 1),
              _buildCountLine('200 PTS', _displayCountB * 200, _displayCountB, _currentLine >= 2),
              _buildCountLine('300 PTS', _displayCountC * 300, _displayCountC, _currentLine >= 3),
              _buildCountLine('400 PTS', _displayCountD * 400, _displayCountD, _currentLine >= 4),
              
              const SizedBox(height: 16),

              Container(
                width: 200,
                height: 2,
                color: Colors.white,
              ),
              
              const SizedBox(height: 8),

              if (_showTotal)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'TOTAL',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 32),
                    Text(
                      '$_totalKills',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCountLine(String pts, int points, int count, bool visible) {
    if (!visible) {
      return const SizedBox(height: 24);
    }
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          SizedBox(
            width: 80,
            child: Text(
              '$points',
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          const SizedBox(width: 8),

          Text(
            pts,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontFamily: 'monospace',
            ),
          ),
          
          const SizedBox(width: 8),

          const Text(
            '←',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
          
          const SizedBox(width: 8),

          SizedBox(
            width: 40,
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}















