import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../3_utils/errors/failures.dart';
import '../../repositories/task_repository.dart';
import '../base_usecase.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Este UseCase es un EJEMPLO.
//! ═══════════════════════════════════════════════════════════════════════════

/// Parametros para eliminar una tarea
class DeleteTaskParams extends Equatable {
  final String taskId;

  const DeleteTaskParams({required this.taskId});

  @override
  List<Object?> get props => [taskId];
}

/// UseCase para eliminar una tarea
///
/// Ejemplo de UseCase que retorna void (sin datos en caso de exito).
/// El Either sera Right(null) en caso de exito.
class DeleteTaskUseCase extends UseCase<void, DeleteTaskParams> {
  final TaskRepository repository;

  DeleteTaskUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(DeleteTaskParams params) async {
    if (params.taskId.isEmpty) {
      return const Left(ValidationFailure('El ID de la tarea es requerido'));
    }

    return repository.deleteTask(params.taskId);
  }
}
