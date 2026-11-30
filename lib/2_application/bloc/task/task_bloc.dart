import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../1_domain/entities/task_entity.dart';
import '../../../1_domain/usecases/task/get_tasks_usecase.dart';
import '../../background/android_home_widget.dart';
import 'task_event.dart';
import 'task_state.dart';

final _logger = Logger('TaskBloc');

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final GetTasksUseCase getTasksUseCase;
  final Future<void> Function(List<TaskEntity>) publishTasks;

  TaskBloc({
    required this.getTasksUseCase,
    this.publishTasks = publishTasksToHomeWidget,
  }) : super(const TaskInitial()) {
    on<LoadTasksEvent>(_onLoadTasks);
  }

  Future<void> _onLoadTasks(
    LoadTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(const TaskLoading());

    final result = await getTasksUseCase();

    // fold de dartz no admite callbacks async — extraer Right manualmente
    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (tasks) => emit(TaskLoaded(tasks: tasks)),
    );

    if (result.isRight()) {
      // Widget update is best-effort — must not break BLoC state if plugin fails
      try {
        await publishTasks(result.getOrElse(() => []));
      } catch (error, stack) {
        _logger.warning('No se pudo actualizar el widget', error, stack);
      }
    }
  }
}
