import 'package:dartz/dartz.dart';

import '../../../3_utils/errors/failures.dart';
import '../../entities/task_entity.dart';
import '../../repositories/task_repository.dart';
import '../base_usecase.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Este UseCase es un EJEMPLO.
//! ═══════════════════════════════════════════════════════════════════════════

/// UseCase para actualizar una tarea
///
/// Recibe directamente la entidad a actualizar.
/// Ejemplo de UseCase con un objeto complejo como parametro.
class UpdateTaskUseCase extends UseCase<TaskEntity, TaskEntity> {
  final TaskRepository repository;

  UpdateTaskUseCase(this.repository);

  @override
  Future<Either<Failure, TaskEntity>> call(TaskEntity task) async {
    // Validacion de negocio
    if (task.title.trim().isEmpty) {
      return const Left(ValidationFailure('El titulo no puede estar vacio'));
    }

    if (task.id.isEmpty) {
      return const Left(ValidationFailure('El ID de la tarea es requerido'));
    }

    return repository.updateTask(task);
  }
}
