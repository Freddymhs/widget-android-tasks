import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../1_domain/usecases/task/get_tasks_usecase.dart';
import 'task_event.dart';
import 'task_state.dart';

//! DELETE — ampliar en FASE_3 con eventos definitivos

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final GetTasksUseCase getTasksUseCase;

  TaskBloc({required this.getTasksUseCase}) : super(const TaskInitial()) {
    on<LoadTasksEvent>(_onLoadTasks);
  }

  Future<void> _onLoadTasks(
    LoadTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(const TaskLoading());

    final result = await getTasksUseCase();

    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (tasks) => emit(TaskLoaded(tasks: tasks)),
    );
  }
}
