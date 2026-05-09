import 'package:dartz/dartz.dart';

import '../../1_domain/entities/task_entity.dart';
import '../../1_domain/repositories/task_repository.dart';
import '../../3_utils/errors/exceptions.dart';
import '../../3_utils/errors/failures.dart';
import '../datasources/local/task_local_datasource.dart';
import '../datasources/remote/task_remote_datasource.dart';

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
      final remoteTasks = await remoteDataSource.getTasks();
      // Cache write is best-effort — failure must not discard successfully fetched data
      try {
        await localDataSource.cacheTasks(remoteTasks);
      } catch (_) {}
      return Right(remoteTasks.map((m) => m.toEntity()).toList());
    } on NetworkException catch (e) {
      return _fallbackToCache(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return _fallbackToCache(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<TaskEntity>>> _fallbackToCache(
    Failure networkFailure,
  ) async {
    try {
      final cachedTasks = await localDataSource.getCachedTasks();
      return Right(cachedTasks.map((m) => m.toEntity()).toList());
    } catch (_) {
      return Left(networkFailure);
    }
  }
}
