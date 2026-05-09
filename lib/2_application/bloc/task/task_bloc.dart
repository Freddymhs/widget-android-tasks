import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home_widget/home_widget.dart';

import '../../../1_domain/entities/task_entity.dart';
import '../../../1_domain/usecases/task/get_tasks_usecase.dart';
import '../../../3_utils/app_constants.dart';
import 'task_event.dart';
import 'task_state.dart';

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

    // fold de dartz no admite callbacks async — extraer Right manualmente
    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (tasks) => emit(TaskLoaded(tasks: tasks)),
    );

    if (result.isRight()) {
      final tasks = result.getOrElse(() => []);
      // Widget update is best-effort — must not break BLoC state if plugin fails
      try {
        await _saveWidgetData(tasks);
      } catch (_) {}
    }
  }

  Future<void> _saveWidgetData(List<TaskEntity> tasks) async {
    final tasksJson = jsonEncode(
      tasks
          .map((t) => {'id': t.id, 'title': t.title, 'completed': t.completed, 'source': t.source})
          .toList(),
    );
    await HomeWidget.saveWidgetData<String>(
      AppConstants.widgetDataKey,
      tasksJson,
    );
    await HomeWidget.updateWidget(name: AppConstants.widgetName);
  }
}
