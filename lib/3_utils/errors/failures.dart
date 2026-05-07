import 'package:equatable/equatable.dart';

// FAILURES - Errores tipados para la capa de dominio
//
// Los Failures representan errores de negocio y se usan con Either[Failure, T]
// para manejar errores de forma funcional sin excepciones.
//
// Flujo: UseCase returns Either[Failure, T] -> BLoC handles -> UI shows error

/// Clase base para todos los failures (errores)
sealed class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Error de autenticacion
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Error de base de datos
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

/// Error de validacion
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Error de red
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Error desconocido
class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}

/// Error de cache
class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// Error de no encontrado
class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

/// Error de servidor
class ServerFailure extends Failure {
  const ServerFailure(super.message);
}
