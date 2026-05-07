import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../3_utils/errors/failures.dart';
import '../../entities/task_entity.dart';
import '../../repositories/task_repository.dart';
import '../base_usecase.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Este UseCase es un EJEMPLO.
//! ═══════════════════════════════════════════════════════════════════════════

/// Parametros para crear una tarea
class CreateTaskParams extends Equatable {
  final String title;
  final String? description;
  final DateTime? dueDate;

  const CreateTaskParams({
    required this.title,
    this.description,
    this.dueDate,
  });

  @override
  List<Object?> get props => [title, description, dueDate];
}

/// UseCase para crear una nueva tarea
///
/// Ejemplo de UseCase con parametros encapsulados.
/// Los parametros se definen como una clase separada que extiende Equatable.
class CreateTaskUseCase extends UseCase<TaskEntity, CreateTaskParams> {
  final TaskRepository repository;

  CreateTaskUseCase(this.repository);

  @override
  Future<Either<Failure, TaskEntity>> call(CreateTaskParams params) async {
    // Validacion de negocio
    if (params.title.trim().isEmpty) {
      return const Left(ValidationFailure('El titulo no puede estar vacio'));
    }

    // Crear la entidad
    final task = TaskEntity(
      id: '', // El ID se genera en el repository/datasource
      title: params.title.trim(),
      description: params.description?.trim(),
      status: TaskStatus.pending,
      createdAt: DateTime.now(),
      dueDate: params.dueDate,
    );

    return repository.createTask(task);
  }
}
