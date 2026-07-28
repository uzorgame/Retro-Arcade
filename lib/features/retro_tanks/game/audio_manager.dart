import 'package:audioplayers/audioplayers.dart';

class RetroTanksAudioManager {
  bool _initialized = false;
  bool _soundEnabled = true;
  double _volume = 1.0;

  final Map<String, AudioPlayer> _players = {};

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
  }

  Future<void> _playSound(String filename) async {
    if (!_soundEnabled) return;
    
    try {
      final player = AudioPlayer();
      await player.setVolume(_volume);
      await player.play(AssetSource(filename));

      player.onPlayerComplete.listen((_) {
        player.dispose();
      });
    } catch (e) {

      print('Audio error: $e');
    }
  }

  void playShoot() {
    _playSound('retro_tanks/sounds/bullet_shot.ogg');
  }

  void playBulletHit() {
    final variant = DateTime.now().millisecondsSinceEpoch % 2 == 0 ? '1' : '2';
    _playSound('retro_tanks/sounds/bullet_hit_$variant.ogg');
  }

  void playHit() {
    _playSound('retro_tanks/sounds/hit.ogg');
  }

  void playTankDestroy() {
    _playSound('retro_tanks/sounds/tankDestroy.ogg');
  }

  void playExplosion({bool big = false}) {
    _playSound(big ? 'retro_tanks/sounds/explosion_2.ogg' : 'retro_tanks/sounds/explosion_1.ogg');
  }

  void playBonusAppear() {
    _playSound('retro_tanks/sounds/powerup_appear.ogg');
  }

  void playBonusPick() {
    _playSound('retro_tanks/sounds/bouns.ogg');
  }

  void playPowerupPick() {
    _playSound('retro_tanks/sounds/powerup_pick.ogg');
  }

  void playExtraLife() {
    _playSound('retro_tanks/sounds/life.ogg');
  }

  void playStageStart() {
    _playSound('retro_tanks/sounds/stage_start.ogg');
  }

  void playLevelComplete() {
    _playSound('retro_tanks/sounds/award.ogg');
  }

  void playGameOver() {
    _playSound('retro_tanks/sounds/game_over.ogg');
  }

  void playPause() {
    _playSound('retro_tanks/sounds/pause.ogg');
  }

  void playStatistics() {
    _playSound('retro_tanks/sounds/statistics_1.ogg');
  }

  void playEat() {
    _playSound('retro_tanks/sounds/eat.ogg');
  }

  AudioPlayer? _movePlayer;
  AudioPlayer? _idlePlayer;
  bool _isMoving = false;

  Future<void> startMoveSound() async {
    if (!_soundEnabled || _isMoving) return;
    _isMoving = true;
    
    stopIdleSound();
    
    try {
      _movePlayer = AudioPlayer();
      await _movePlayer!.setVolume(_volume * 0.5);
      await _movePlayer!.setReleaseMode(ReleaseMode.loop);
      await _movePlayer!.play(AssetSource('retro_tanks/sounds/walk.wav'));
    } catch (e) {

    }
  }

  void stopMoveSound() {
    _isMoving = false;
    _movePlayer?.stop();
    _movePlayer?.dispose();
    _movePlayer = null;
  }

  Future<void> startIdleSound() async {
    if (!_soundEnabled || _isMoving) return;
    
    try {
      _idlePlayer = AudioPlayer();
      await _idlePlayer!.setVolume(_volume * 0.3);
      await _idlePlayer!.setReleaseMode(ReleaseMode.loop);
      await _idlePlayer!.play(AssetSource('retro_tanks/sounds/idle.wav'));
    } catch (e) {

    }
  }

  void stopIdleSound() {
    _idlePlayer?.stop();
    _idlePlayer?.dispose();
    _idlePlayer = null;
  }

  Future<void> playSlide() async {
    _playSound('retro_tanks/sounds/slide.wav');
  }

  void stopAll() {
    stopMoveSound();
    stopIdleSound();
  }

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    if (!_soundEnabled) {
      stopAll();
    }
  }

  void setVolume(double volume) {
    _volume = volume.clamp(0.0, 1.0);
  }

  bool get isSoundEnabled => _soundEnabled;

  double get volume => _volume;
}
