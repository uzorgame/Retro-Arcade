import 'package:flutter/foundation.dart';

class Logger {
  static final Logger _instance = Logger._internal();
  factory Logger() => _instance;
  Logger._internal();

  void debug(String message, {Map<String, dynamic>? context}) {
    if (kDebugMode) {
      final contextStr = context != null ? ' | Context: $context' : '';
      debugPrint('[DEBUG] $message$contextStr');
    }
  }

  void info(String message, {Map<String, dynamic>? context}) {
    if (kDebugMode) {
      final contextStr = context != null ? ' | Context: $context' : '';
      debugPrint('[INFO] $message$contextStr');
    }
  }

  void warning(String message, {Map<String, dynamic>? context, dynamic error}) {
    if (kDebugMode) {
      final contextStr = context != null ? ' | Context: $context' : '';
      final errorStr = error != null ? ' | Error: $error' : '';
      debugPrint('[WARNING] $message$contextStr$errorStr');
    }
  }

  void error(String message, {
    Map<String, dynamic>? context,
    dynamic error,
    StackTrace? stackTrace,
  }) {
    if (kDebugMode) {
      final contextStr = context != null ? ' | Context: $context' : '';
      final errorStr = error != null ? ' | Error: $error' : '';
      final stackStr = stackTrace != null ? ' | Stack: $stackTrace' : '';
      debugPrint('[ERROR] $message$contextStr$errorStr$stackStr');
    }
  }

  void performance(String operation, Duration duration) {
    if (kDebugMode) {
      debugPrint('[PERFORMANCE] $operation took ${duration.inMilliseconds}ms');
    }
  }
}



