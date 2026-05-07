import 'package:dartz/dartz.dart';

import '../../1_domain/entities/task_entity.dart';
import '../../1_domain/repositories/task_repository.dart';
import '../../3_utils/errors/exceptions.dart';
import '../../3_utils/errors/failures.dart';
import '../datasources/local/task_local_datasource.dart';
import '../datasources/remote/task_remote_datasource.dart';
import '../models/task_model.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Este archivo es un EJEMPLO.
//! ═══════════════════════════════════════════════════════════════════════════

/// Implementacion del repositorio de tareas
///
/// El Repository es el puente entre Domain y Data.
/// Responsabilidades:
/// - Decidir de donde obtener datos (remote vs local)
/// - Convertir Exceptions a Failures
/// - Convertir Models a Entities
/// - Manejar estrategia de cache
class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource remoteDataSource;
  final TaskLocalDataSource localDataSource;

  TaskRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<TaskEntity>>> getTasks() async {
    try {
      // Intentar obtener del remoto
      final remoteTasks = await remoteDataSource.getTasks();

      // Guardar en cache
      await localDataSource.cacheTasks(remoteTasks);

      // Convertir a entities y retornar
      return Right(remoteTasks.map((m) => m.toEntity()).toList());
    } on NetworkException catch (e) {
      // Si falla la red, intentar cache
      try {
        final cachedTasks = await localDataSource.getCachedTasks();
        if (cachedTasks.isNotEmpty) {
          return Right(cachedTasks.map((m) => m.toEntity()).toList());
        }
        return Left(NetworkFailure(e.message));
      } catch (_) {
        return Left(NetworkFailure(e.message));
      }
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> getTaskById(String id) async {
    try {
      final task = await remoteDataSource.getTaskById(id);
      await localDataSource.cacheTask(task);
      return Right(task.toEntity());
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on NetworkException catch (e) {
      // Intentar cache
      final cached = await localDataSource.getCachedTask(id);
      if (cached != null) {
        return Right(cached.toEntity());
      }
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> createTask(TaskEntity task) async {
    try {
      final model = TaskModel.fromEntity(task);
      final created = await remoteDataSource.createTask(model);
      await localDataSource.cacheTask(created);
      return Right(created.toEntity());
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> updateTask(TaskEntity task) async {
    try {
      final model = TaskModel.fromEntity(task);
      final updated = await remoteDataSource.updateTask(model);
      await localDataSource.cacheTask(updated);
      return Right(updated.toEntity());
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTask(String id) async {
    try {
      await remoteDataSource.deleteTask(id);
      await localDataSource.removeCachedTask(id);
      return const Right(null);
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> completeTask(String id) async {
    try {
      final task = await remoteDataSource.getTaskById(id);
      final completedTask = task.copyWith(
        status: TaskStatus.completed.name,
        completedAt: DateTime.now(),
      );
      final updated = await remoteDataSource.updateTask(completedTask);
      await localDataSource.cacheTask(updated);
      return Right(updated.toEntity());
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<TaskEntity>>> getTasksByStatus(
    TaskStatus status,
  ) async {
    final result = await getTasks();
    return result.map(
      (tasks) => tasks.where((t) => t.status == status).toList(),
    );
  }
}
