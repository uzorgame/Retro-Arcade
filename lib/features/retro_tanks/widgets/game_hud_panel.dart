import 'package:flutter/material.dart';
import '../game/game_state.dart';


class GameHudPanel extends StatelessWidget {
  final GlobalGameState gameState;
  final int remainingEnemies;
  final int currentLevel;

  const GameHudPanel({
    super.key,
    required this.gameState,
    required this.remainingEnemies,
    required this.currentLevel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          _buildEnemyCounter(),
          
          const SizedBox(height: 16),

          _buildPlayerInfo(PlayerId.p1, gameState.p1Data),
          
          const SizedBox(height: 16),

          _buildLevelIndicator(),
        ],
      ),
    );
  }

  Widget _buildEnemyCounter() {

    final enemyCount = remainingEnemies.clamp(0, 20);
    
    return Column(
      children: [
        const Text(
          'ENEMIES',
          style: TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 2,
          runSpacing: 2,
          children: List.generate(
            enemyCount,
            (index) => Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: Colors.red.shade700,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$enemyCount',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerInfo(PlayerId playerId, PlayerData data) {
    return Column(
      children: [

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.green,
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text(
            '1P',
            style: TextStyle(
              color: Colors.black,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ),
        
        const SizedBox(height: 4),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: Image.asset(
                'assets/retro_tanks/sprites/lives.png',
                fit: BoxFit.contain,
                filterQuality: FilterQuality.none,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.favorite,
                    color: Colors.red,
                    size: 14,
                  );
                },
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '${data.lives}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),

        const SizedBox(height: 4),
        Text(
          '${data.score}',
          style: TextStyle(
            color: Colors.amber.shade300,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  Widget _buildLevelIndicator() {
    return Column(
      children: [

        SizedBox(
          width: 24,
          height: 24,
          child: Image.asset(
            'assets/retro_tanks/sprites/flag.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.none,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.flag,
                color: Colors.orange,
                size: 20,
              );
            },
          ),
        ),
        
        const SizedBox(height: 2),

        Text(
          '$currentLevel',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}
