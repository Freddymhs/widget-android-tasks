import 'package:dartz/dartz.dart';

import '../../../3_utils/errors/failures.dart';
import '../../entities/task_entity.dart';
import '../../repositories/task_repository.dart';
import '../base_usecase.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Este UseCase es un EJEMPLO.
//! ═══════════════════════════════════════════════════════════════════════════

/// UseCase para obtener todas las tareas
///
/// Ejemplo de UseCase sin parametros.
/// Retorna Either<Failure, List<TaskEntity>>
class GetTasksUseCase extends UseCaseWithoutParams<List<TaskEntity>> {
  final TaskRepository repository;

  GetTasksUseCase(this.repository);

  @override
  Future<Either<Failure, List<TaskEntity>>> call() async {
    return repository.getTasks();
  }
}
