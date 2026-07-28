import 'package:equatable/equatable.dart';

class ScoreEntry extends Equatable {
  final String userId;
  final String playerName;
  final int score;
  final DateTime timestamp;
  final String deviceId;

  const ScoreEntry({
    required this.userId,
    required this.playerName,
    required this.score,
    required this.timestamp,
    required this.deviceId,
  });

  @override
  List<Object?> get props => [userId, playerName, score, timestamp, deviceId];
}



