
class AppConstants {

  static const String appName = 'Retro Arcade';
  static const String appVersion = '1.0.0';

  static const String hiveBoxGameSettings = 'game_settings';
  static const String hiveBoxScores = 'scores';
  static const String hiveBoxAppPreferences = 'app_preferences';

  static const String keyRetroTanksModernBestScore = 'retro_tanks_modern_best_score';

  static const String keySoundEnabled = 'sound_enabled';
  static const String keyVibrationEnabled = 'vibration_enabled';
  static const String keyMusicEnabled = 'music_enabled';
  static const String keyThemeMode = 'theme_mode';

  static const String keyRetroTanksModernSettings = 'retro_tanks_modern_settings';

  static const int targetFPS = 60;
  static const int frameDurationMs = 16; // ~60 FPS

  static const double minTouchTarget = 48.0; // Material Design guideline
  static const double minTextSize = 14.0; // Accessibility minimum
  static const double minContrastRatio = 4.5; // WCAG AA

  static const Duration networkTimeout = Duration(seconds: 10);
  static const Duration animationDuration = Duration(milliseconds: 300);

  static const int maxRetries = 3;
  static const int maxLeaderboardEntries = 100;
}

