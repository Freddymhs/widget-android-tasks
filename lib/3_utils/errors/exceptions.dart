// EXCEPTIONS - Excepciones tipadas para la capa de datos
//
// Las excepciones se lanzan en la capa de datos (DataSources)
// y se convierten a Failures en los Repositories.
//
// Flujo: DataSource throws Exception -> Repository catches -> Returns Failure

/// Excepcion base de la aplicacion
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalException;

  AppException({
    required this.message,
    this.code,
    this.originalException,
  });

  @override
  String toString() =>
      'AppException: $message${code != null ? ' (Code: $code)' : ''}';
}

/// Excepcion de autenticacion
class AuthException extends AppException {
  AuthException({
    required super.message,
    super.code,
    super.originalException,
  });
}

/// Excepcion de base de datos
class DatabaseException extends AppException {
  DatabaseException({
    required super.message,
    super.code,
    super.originalException,
  });
}

/// Excepcion de red
class NetworkException extends AppException {
  NetworkException({
    required super.message,
    super.code,
    super.originalException,
  });
}

/// Excepcion de validacion
class ValidationException extends AppException {
  ValidationException({
    required super.message,
    super.code,
    super.originalException,
  });
}

/// Excepcion de cache
class CacheException extends AppException {
  CacheException({
    required super.message,
    super.code,
    super.originalException,
  });
}

/// Excepcion de no encontrado
class NotFoundException extends AppException {
  NotFoundException({
    required super.message,
    super.code,
    super.originalException,
  });
}

/// Excepcion de servidor
class ServerException extends AppException {
  ServerException({
    required super.message,
    super.code,
    super.originalException,
  });
}
