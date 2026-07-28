import 'dart:convert';
import 'package:retro_arcade_collection/features/leaderboard/domain/entities/score_entry.dart';

class ScoreModel extends ScoreEntry {
  const ScoreModel({
    required super.userId,
    required super.playerName,
    required super.score,
    required super.timestamp,
    required super.deviceId,
  });

  factory ScoreModel.fromScoreEntry(ScoreEntry entry) {
    return ScoreModel(
      userId: entry.userId,
      playerName: entry.playerName,
      score: entry.score,
      timestamp: entry.timestamp,
      deviceId: entry.deviceId,
    );
  }




  factory ScoreModel.fromJson(String jsonString) {
    final data = jsonDecode(jsonString) as Map<String, dynamic>;
    return ScoreModel(
      userId: data['userId'] as String? ?? '',
      playerName: data['playerName'] as String? ?? 'Player',
      score: data['score'] as int,
      timestamp: DateTime.parse(data['timestamp'] as String),
      deviceId: data['deviceId'] as String? ?? '',
    );
  }




  String toJson() {
    return jsonEncode({
      'userId': userId,
      'playerName': playerName,
      'score': score,
      'timestamp': timestamp.toIso8601String(),
      'deviceId': deviceId,
    });
  }
}

