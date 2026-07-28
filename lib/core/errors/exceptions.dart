
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException(this.message, {this.code, this.originalError});

  @override
  String toString() => message;
}

class StorageException extends AppException {
  StorageException(super.message, {super.code, super.originalError});
}

class NetworkException extends AppException {
  NetworkException(super.message, {super.code, super.originalError});
}

class FirebaseException extends AppException {
  FirebaseException(super.message, {super.code, super.originalError});
}

class GameLogicException extends AppException {
  GameLogicException(super.message, {super.code, super.originalError});
}

class ValidationException extends AppException {
  ValidationException(super.message, {super.code, super.originalError});
}

class ConfigurationException extends AppException {
  ConfigurationException(super.message, {super.code, super.originalError});
}



