import 'package:dartz/dartz.dart';

import '../../3_utils/errors/failures.dart';
import '../entities/task_entity.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Este archivo es un EJEMPLO. Reemplazalo con tu propio repository.
//!
//! Para crear tu repository:
//! 1. Copia este archivo y renombralo (ej: user_repository.dart)
//! 2. Define la interface con los metodos que necesites
//! 3. Implementa en 0_data/repositories/
//! 4. Elimina este archivo cuando termines
//! ═══════════════════════════════════════════════════════════════════════════

/// Interface del repositorio de tareas
///
/// Esta es una INTERFACE (abstract class en Dart). La implementacion
/// real esta en 0_data/repositories/task_repository_impl.dart
///
/// Esto permite:
/// - Desacoplar la logica de negocio de la implementacion
/// - Facilitar testing con mocks
/// - Cambiar la implementacion sin afectar el dominio
abstract class TaskRepository {
  /// Obtiene todas las tareas
  Future<Either<Failure, List<TaskEntity>>> getTasks();

  /// Obtiene una tarea por ID
  Future<Either<Failure, TaskEntity>> getTaskById(String id);

  /// Crea una nueva tarea
  Future<Either<Failure, TaskEntity>> createTask(TaskEntity task);

  /// Actualiza una tarea existente
  Future<Either<Failure, TaskEntity>> updateTask(TaskEntity task);

  /// Elimina una tarea por ID
  Future<Either<Failure, void>> deleteTask(String id);

  /// Marca una tarea como completada
  Future<Either<Failure, TaskEntity>> completeTask(String id);

  /// Obtiene tareas por estado
  Future<Either<Failure, List<TaskEntity>>> getTasksByStatus(TaskStatus status);
}
