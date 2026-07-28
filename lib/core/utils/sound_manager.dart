import 'package:audioplayers/audioplayers.dart';

class SoundManager {
  static final SoundManager _instance = SoundManager._internal();
  factory SoundManager() => _instance;
  SoundManager._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _soundEnabled = true;

  bool get soundEnabled => _soundEnabled;

  Future<void> toggleSound() async {
    _soundEnabled = !_soundEnabled;
    if (!_soundEnabled) {
      await _audioPlayer.stop();
    }
  }

  Future<void> playSound(String soundPath) async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(AssetSource(soundPath));
    } catch (e) {

      print('Error playing sound: $e');
    }
  }

  Future<void> playBlockPlacementSound() async {
    await playSound('sounds/click.mp3');
  }

  Future<void> playLineClearSound() async {
    await playSound('sounds/whoosh.mp3');
  }

  Future<void> playGameOverSound() async {
    await playSound('sounds/game_over.mp3');
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}

