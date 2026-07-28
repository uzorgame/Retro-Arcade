import 'package:flutter/foundation.dart';
import 'package:retro_arcade_collection/core/errors/exceptions.dart';
import 'package:retro_arcade_collection/core/errors/logger.dart';

class ErrorHandler {
  static final ErrorHandler _instance = ErrorHandler._internal();
  factory ErrorHandler() => _instance;
  ErrorHandler._internal();

  final Logger _logger = Logger();

  String handleError(dynamic error, {StackTrace? stackTrace}) {

    _logger.error('Error occurred', error: error, stackTrace: stackTrace);

    if (error is AppException) {
      return _handleAppException(error);
    }

    if (error is Exception) {
      return _handleGenericException(error);
    }

    return 'An unexpected error occurred. Please try again.';
  }

  String _handleAppException(AppException exception) {
    switch (exception.runtimeType) {
      case StorageException:
        return 'Storage error: ${exception.message}';
      case NetworkException:
        return 'Network error: ${exception.message}';
      case GameLogicException:
        return 'Game error: ${exception.message}';
      case ValidationException:
        return 'Validation error: ${exception.message}';
      case ConfigurationException:
        return 'Configuration error: ${exception.message}';
      default:
        return exception.message;
    }
  }

  String _handleGenericException(Exception exception) {
    final message = exception.toString();
    
    if (message.contains('network') || message.contains('internet')) {
      return 'No internet connection. Please check your network.';
    }
    
    if (message.contains('timeout')) {
      return 'Request timed out. Please try again.';
    }
    
    if (message.contains('permission') || message.contains('denied')) {
      return 'Permission denied. Please check app permissions.';
    }

    return 'An error occurred: $message';
  }

  Future<T?> handleErrorWithRetry<T>({
    required Future<T> Function() operation,
    int maxRetries = 3,
    Duration? delay,
    String? errorMessage,
  }) async {
    int attempts = 0;
    
    while (attempts < maxRetries) {
      try {
        return await operation();
      } catch (e, stackTrace) {
        attempts++;
        
        if (attempts >= maxRetries) {
          handleError(e, stackTrace: stackTrace);
          return null;
        }
        
        if (delay != null) {
          await Future.delayed(delay);
        }
      }
    }
    
    return null;
  }

  void reportError(dynamic error, StackTrace? stackTrace, {Map<String, dynamic>? context}) {
    if (kDebugMode) {
      _logger.error('Error reported', 
        error: error, 
        stackTrace: stackTrace,
        context: context,
      );
    }

  }

  static void handleFlutterError(FlutterErrorDetails details) {
    final errorHandler = ErrorHandler();
    errorHandler._logger.error(
      'Flutter framework error: ${details.exception}',
      error: details.exception,
      stackTrace: details.stack,
    );

    if (kDebugMode) {
      FlutterError.presentError(details);
    }
  }

  static void handleZoneError(Object error, StackTrace stackTrace) {
    final errorHandler = ErrorHandler();
    errorHandler.handleError(error, stackTrace: stackTrace);
  }
}

