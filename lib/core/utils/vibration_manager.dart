import 'package:vibration/vibration.dart';

class VibrationManager {
  static final VibrationManager _instance = VibrationManager._internal();
  factory VibrationManager() => _instance;
  VibrationManager._internal();

  bool _vibrationEnabled = true;

  bool get vibrationEnabled => _vibrationEnabled;

  Future<void> toggleVibration() async {
    _vibrationEnabled = !_vibrationEnabled;
  }

  Future<void> vibrate({
    required int duration,
  }) async {
    if (!_vibrationEnabled) return;
    
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator ?? false) {
      await Vibration.vibrate(duration: duration);
    }
  }

  Future<void> vibrateFoodEaten() async {
    await vibrate(duration: 25);
  }

  Future<void> vibrateGameOver() async {
    await vibrate(duration: 70);
  }

  Future<void> vibrateNewRecord() async {
    await vibrate(duration: 110);
  }

  Future<void> vibrateBlockPlacement() async {
    await vibrate(duration: 50);
  }

  Future<void> vibrateLineClear() async {
    await vibrate(duration: 100);
  }
}



