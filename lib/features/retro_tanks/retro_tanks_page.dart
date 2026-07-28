import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import 'package:go_router/go_router.dart';
import 'game/retro_tanks_game.dart';
import 'game/game_state.dart';
import 'widgets/game_controls.dart';
import 'widgets/main_menu.dart';
import 'widgets/stage_screen.dart';
import 'widgets/statistics_screen.dart';
import 'widgets/game_over_screen.dart';

enum ScreenState { menu, stageIntro, playing, paused, statistics, gameOver }

class RetroTanksPage extends StatefulWidget {
  const RetroTanksPage({super.key});

  @override
  State<RetroTanksPage> createState() => _RetroTanksPageState();
}

class _RetroTanksPageState extends State<RetroTanksPage> {
  RetroTanksGame? game;
  ScreenState screenState = ScreenState.menu;
  int currentLevel = 1;
  bool _gameStartedOnce = false;
  
  Key _gameKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _startGame() {
    currentLevel = 1;
    
    _gameKey = UniqueKey();
    game = RetroTanksGame(onGameOver: _onGameOver, onLevelComplete: _onLevelComplete);
    
    _showStageIntro();
  }

  void _showStageIntro() => setState(() => screenState = ScreenState.stageIntro);

  void _onStageIntroComplete() async {
    setState(() {
      screenState = ScreenState.playing;
      _gameStartedOnce = true;
    });
    
    await Future.delayed(const Duration(milliseconds: 50));
    
    if (game != null) {
      int attempts = 0;
      while (!game!.isLoaded && attempts < 30) {
        await Future.delayed(const Duration(milliseconds: 100));
        attempts++;
        print('Waiting for game to load... attempt $attempts, isLoaded: ${game!.isLoaded}');
      }
      
      if (game!.isLoaded) {
        print('Game loaded, starting...');
        await game!.startGame(GameMode.single);
      } else {
        print('Game failed to load after ${attempts * 100}ms');
      }
    }
  }

  void _onGameOver() => setState(() => screenState = ScreenState.gameOver);
  void _onLevelComplete() => setState(() => screenState = ScreenState.statistics);

  void _onStatisticsComplete() {
    if (game != null) {
      currentLevel = game!.levelLoader.getNextLevel(currentLevel);
      game!.gameState.currentLevel = currentLevel;
      game!.gameState.p1Data.resetKillCount();
    }
    _showStageIntro();
  }

  void _onGameOverComplete() {
    setState(() {
      screenState = ScreenState.menu;
      _gameStartedOnce = false;
      game = null;
    });
  }

  void _pauseGame() {
    if (game == null) return;
    if (screenState == ScreenState.playing) {
      game!.togglePause();
      setState(() => screenState = game!.isPaused ? ScreenState.paused : ScreenState.playing);
    } else if (screenState == ScreenState.paused) {
      game!.togglePause();
      setState(() => screenState = ScreenState.playing);
    }
  }

  void _goBack() {
    game?.audioManager.stopAll();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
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
        child: Stack(
        children: [
          if (_gameStartedOnce && game != null && (screenState == ScreenState.playing || screenState == ScreenState.paused))
            _buildGameScreen(),
          if (screenState == ScreenState.menu)
            RetroTanksMainMenu(onStartGame: _startGame, onBack: _goBack),
          if (screenState == ScreenState.stageIntro)
            StageScreen(level: currentLevel, onComplete: _onStageIntroComplete),
          if (screenState == ScreenState.paused)
            _buildPauseOverlay(),
          if (screenState == ScreenState.statistics && game != null)
            StatisticsScreen(level: currentLevel, playerData: game!.gameState.p1Data, onComplete: _onStatisticsComplete),
          if (screenState == ScreenState.gameOver)
            RetroTanksGameOverScreen(onComplete: _onGameOverComplete),
        ],
        ),
      ),
    );
  }

  Widget _buildGameScreen() {
    return SafeArea(
      child: Row(
        children: [

          SizedBox(
            width: 160,
              child: Column(
                children: [

                  Padding(
                    padding: const EdgeInsets.only(left: 8, right: 8, top: 0, bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFF636363).withOpacity(0.5),
                          width: 1,
                        ),
                      ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _hudRow('STAGE', '$currentLevel', Colors.orange),
                        const SizedBox(height: 4),
                        _hudRow('1P ♥', '${game!.gameState.p1Data.lives}', Colors.green),
                        const SizedBox(height: 4),
                        _hudRow('SCORE', '${game!.gameState.p1Data.score}', Colors.amber),
                        const SizedBox(height: 4),
                      ValueListenableBuilder<int>(
                        valueListenable: game!.remainingEnemies,
                        builder: (context, count, _) => _hudRow('ENEMIES', '$count', Colors.red),
                      ),
                      ],
                    ),
                    ),
                  ),
                  
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Center(
                        child: RetroTanksDPad(
                        onDirectionChanged: (dir) {
                          if (screenState == ScreenState.playing) game?.setPlayerDirection(dir);
                        },
                        onDirectionReleased: () {
                          if (screenState == ScreenState.playing) game?.stopPlayer();
                        },
                      ),
                      ),
                    ),
                  ),
                ],
            ),
          ),
          
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Размер игрового поля в пикселях (26x26 клеток по 16px)
                  const double gameFieldSize = 26 * 16.0; // 416px
                  
                  // Границы: внешняя (3px) + внутренняя (2px) = 5px с каждой стороны = 10px всего
                  const double totalBorderWidth = (3.0 + 2.0) * 2;
                  
                  // Небольшой отступ для визуального комфорта (2px с каждой стороны = 4px всего)
                  const double padding = 4.0;
                  
                  // Доступный размер для игрового контента
                  final maxSize = constraints.maxHeight < constraints.maxWidth 
                      ? constraints.maxHeight 
                      : constraints.maxWidth;
                  
                  // Размер области для игрового контента (с учетом границ и отступов)
                  final availableSize = maxSize - totalBorderWidth - padding;
                  
                  return Center(
                    child: Container(
                      width: maxSize,
                      height: maxSize,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFF636363),
                          width: 3,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFB85C38).withOpacity(0.3),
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
                          child: SizedBox(
                            width: availableSize,
                            height: availableSize,
                            child: FittedBox(
                              fit: BoxFit.contain,
                              alignment: Alignment.center,
                              child: SizedBox(
                                width: gameFieldSize,
                                height: gameFieldSize,
                      child: GameWidget(key: _gameKey, game: game!),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          
          SizedBox(
            width: 100,
              child: Column(
                children: [

                  Padding(
                  padding: const EdgeInsets.only(top: 4, left: 8, right: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [

                        GestureDetector(
                          onTap: _pauseGame,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                            color: Colors.grey.shade800.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF636363), width: 2),
                            ),
                            child: const Icon(Icons.pause, color: Colors.white, size: 20),
                          ),
                        ),
                        const SizedBox(width: 4),

                        GestureDetector(
                          onTap: _goBack,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                            color: const Color(0xFFB85C38).withOpacity(0.8),
                              borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFB85C38), width: 2),
                            ),
                            child: const Icon(Icons.home, color: Colors.white, size: 20),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFF636363).withOpacity(0.5),
                        width: 1,
                      ),
                    ),
                    child: ValueListenableBuilder<int>(
                      valueListenable: game!.remainingEnemies,
                      builder: (context, count, _) => Wrap(
                      spacing: 3,
                      runSpacing: 3,
                      children: List.generate(
                          count.clamp(0, 20),
                        (_) => Container(
                          width: 8, height: 8,
                          decoration: BoxDecoration(
                              color: Colors.red.shade400,
                            borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  const Spacer(),
                  
                  Padding(
                  padding: const EdgeInsets.only(bottom: 16, left: 2),
                    child: GestureDetector(
                      onTapDown: (_) {
                        if (screenState == ScreenState.playing) game?.playerFire();
                      },
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [
                          Colors.red.shade500.withOpacity(0.9),
                          Colors.red.shade900.withOpacity(0.9),
                        ]),
                          border: Border.all(color: Colors.red.shade300, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.local_fire_department, color: Colors.orange, size: 28),
                            Text('FIRE', style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hudRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildPauseOverlay() {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
          decoration: BoxDecoration(
            color: Colors.black,
            border: Border.all(color: Colors.amber, width: 3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('PAUSE', style: TextStyle(color: Colors.amber, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: 8)),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: _pauseGame,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('CONTINUE', style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
