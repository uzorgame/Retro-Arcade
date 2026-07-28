import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:retro_arcade_collection/core/constants/app_constants.dart';
import 'package:retro_arcade_collection/core/errors/exceptions.dart';


class StorageManager {
  static final StorageManager _instance = StorageManager._internal();
  factory StorageManager() => _instance;
  StorageManager._internal();

  Box? _gameSettingsBox;
  Box? _scoresBox;
  Box? _appPreferencesBox;

  Future<void> initialize() async {
    try {
      _gameSettingsBox = await Hive.openBox(AppConstants.hiveBoxGameSettings);
      _scoresBox = await Hive.openBox(AppConstants.hiveBoxScores);
      _appPreferencesBox = await Hive.openBox(AppConstants.hiveBoxAppPreferences);
    } catch (e) {
      throw StorageException('Failed to initialize storage: $e');
    }
  }


  Future<int> getBestScore(String gameKey) async {
    try {
      if (_scoresBox == null) {

        final prefs = await SharedPreferences.getInstance();
        return prefs.getInt(gameKey) ?? 0;
      }
      return _scoresBox!.get(gameKey, defaultValue: 0) as int;
    } catch (e) {
      throw StorageException('Failed to get best score: $e');
    }
  }

  Future<void> saveBestScore(String gameKey, int score) async {
    try {
      final currentBest = await getBestScore(gameKey);
      if (score > currentBest) {
        if (_scoresBox != null) {
          await _scoresBox!.put(gameKey, score);
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(gameKey, score);
      }
    } catch (e) {
      throw StorageException('Failed to save best score: $e');
    }
  }


  Future<bool> getSoundEnabled() async {
    try {
      if (_appPreferencesBox != null) {
        return _appPreferencesBox!.get(AppConstants.keySoundEnabled, defaultValue: true) as bool;
      }
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(AppConstants.keySoundEnabled) ?? true;
    } catch (e) {
      return true; // Default enabled
    }
  }

  Future<void> setSoundEnabled(bool enabled) async {
    try {
      if (_appPreferencesBox != null) {
        await _appPreferencesBox!.put(AppConstants.keySoundEnabled, enabled);
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.keySoundEnabled, enabled);
    } catch (e) {
      throw StorageException('Failed to save sound setting: $e');
    }
  }

  Future<bool> getVibrationEnabled() async {
    try {
      if (_appPreferencesBox != null) {
        return _appPreferencesBox!.get(AppConstants.keyVibrationEnabled, defaultValue: true) as bool;
      }
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(AppConstants.keyVibrationEnabled) ?? true;
    } catch (e) {
      return true;
    }
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    try {
      if (_appPreferencesBox != null) {
        await _appPreferencesBox!.put(AppConstants.keyVibrationEnabled, enabled);
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.keyVibrationEnabled, enabled);
    } catch (e) {
      throw StorageException('Failed to save vibration setting: $e');
    }
  }


  Future<Map<String, dynamic>?> getGameSettings(String gameKey) async {
    try {
      if (_gameSettingsBox != null) {
        return _gameSettingsBox!.get(gameKey) as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      throw StorageException('Failed to get game settings: $e');
    }
  }

  Future<void> saveGameSettings(String gameKey, Map<String, dynamic> settings) async {
    try {
      if (_gameSettingsBox != null) {
        await _gameSettingsBox!.put(gameKey, settings);
      }
    } catch (e) {
      throw StorageException('Failed to save game settings: $e');
    }
  }


  Future<T?> get<T>(String key, {T? defaultValue}) async {
    try {
      if (_appPreferencesBox != null) {
        return _appPreferencesBox!.get(key, defaultValue: defaultValue) as T?;
      }
      final prefs = await SharedPreferences.getInstance();
      if (T == bool) {
        return (prefs.getBool(key) ?? defaultValue) as T?;
      } else if (T == int) {
        return (prefs.getInt(key) ?? defaultValue) as T?;
      } else if (T == double) {
        return (prefs.getDouble(key) ?? defaultValue) as T?;
      } else if (T == String) {
        return (prefs.getString(key) ?? defaultValue) as T?;
      }
      return defaultValue;
    } catch (e) {
      throw StorageException('Failed to get value: $e');
    }
  }

  Future<void> set<T>(String key, T value) async {
    try {
      if (_appPreferencesBox != null) {
        await _appPreferencesBox!.put(key, value);
      }
      final prefs = await SharedPreferences.getInstance();
      if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is int) {
        await prefs.setInt(key, value);
      } else if (value is double) {
        await prefs.setDouble(key, value);
      } else if (value is String) {
        await prefs.setString(key, value);
      }
    } catch (e) {
      throw StorageException('Failed to save value: $e');
    }
  }

  Future<void> clearAll() async {
    try {
      if (_scoresBox != null) await _scoresBox!.clear();
      if (_gameSettingsBox != null) await _gameSettingsBox!.clear();
      if (_appPreferencesBox != null) await _appPreferencesBox!.clear();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (e) {
      throw StorageException('Failed to clear storage: $e');
    }
  }

  Future<void> close() async {
    await _gameSettingsBox?.close();
    await _scoresBox?.close();
    await _appPreferencesBox?.close();
  }
}

