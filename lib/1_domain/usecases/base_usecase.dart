import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../3_utils/errors/failures.dart';

/// ============================================================
/// BASE USECASE - Clases base para todos los Use Cases
/// ============================================================
///
/// Un UseCase representa una operacion de negocio unica.
/// Siempre retorna Either<Failure, T> para manejo funcional de errores.
///
/// Ejemplo de uso:
/// ```dart
/// class GetUserUseCase extends UseCase<User, GetUserParams> {
///   @override
///   Future<Either<Failure, User>> call(GetUserParams params) async {
///     return await repository.getUser(params.id);
///   }
/// }
/// ```

/// Clase base para UseCases que reciben parametros
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Clase base para UseCases sin parametros
abstract class UseCaseWithoutParams<Type> {
  Future<Either<Failure, Type>> call();
}

/// Clase para representar "sin parametros" en UseCases
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
