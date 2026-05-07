import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../1_domain/entities/task_entity.dart';
import '../../../1_domain/usecases/task/create_task_usecase.dart';
import '../../../1_domain/usecases/task/delete_task_usecase.dart';
import '../../../1_domain/usecases/task/get_tasks_usecase.dart';
import '../../../1_domain/usecases/task/update_task_usecase.dart';
import 'task_event.dart';
import 'task_state.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Este archivo es un EJEMPLO de BLoC.
//! ═══════════════════════════════════════════════════════════════════════════

/// BLoC para manejar el estado de las tareas
///
/// Patrón: Event -> BLoC -> State
/// 1. UI dispara un Event
/// 2. BLoC procesa el Event usando UseCases
/// 3. BLoC emite nuevo State
/// 4. UI se reconstruye con el nuevo State
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final GetTasksUseCase getTasksUseCase;
  final CreateTaskUseCase createTaskUseCase;
  final UpdateTaskUseCase updateTaskUseCase;
  final DeleteTaskUseCase deleteTaskUseCase;

  TaskBloc({
    required this.getTasksUseCase,
    required this.createTaskUseCase,
    required this.updateTaskUseCase,
    required this.deleteTaskUseCase,
  }) : super(const TaskInitial()) {
    // Registrar handlers para cada evento
    on<LoadTasksEvent>(_onLoadTasks);
    on<CreateTaskEvent>(_onCreateTask);
    on<UpdateTaskEvent>(_onUpdateTask);
    on<DeleteTaskEvent>(_onDeleteTask);
    on<CompleteTaskEvent>(_onCompleteTask);
    on<FilterTasksEvent>(_onFilterTasks);
  }

  /// Handler: Cargar tareas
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

  /// Handler: Crear tarea
  Future<void> _onCreateTask(
    CreateTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TaskLoaded) return;

    emit(const TaskLoading());

    final result = await createTaskUseCase(
      CreateTaskParams(
        title: event.title,
        description: event.description,
        dueDate: event.dueDate,
      ),
    );

    result.fold(
      (failure) {
        emit(TaskError(failure.message));
        // Restaurar estado anterior
        emit(currentState);
      },
      (newTask) {
        final updatedTasks = [...currentState.tasks, newTask];
        emit(TaskOperationSuccess(
          message: 'Tarea creada exitosamente',
          tasks: updatedTasks,
        ));
        emit(TaskLoaded(tasks: updatedTasks, filter: currentState.filter));
      },
    );
  }

  /// Handler: Actualizar tarea
  Future<void> _onUpdateTask(
    UpdateTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TaskLoaded) return;

    final result = await updateTaskUseCase(event.task);

    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (updatedTask) {
        final updatedTasks = currentState.tasks.map((t) {
          return t.id == updatedTask.id ? updatedTask : t;
        }).toList();
        emit(TaskOperationSuccess(
          message: 'Tarea actualizada',
          tasks: updatedTasks,
        ));
        emit(TaskLoaded(tasks: updatedTasks, filter: currentState.filter));
      },
    );
  }

  /// Handler: Eliminar tarea
  Future<void> _onDeleteTask(
    DeleteTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TaskLoaded) return;

    final result = await deleteTaskUseCase(
      DeleteTaskParams(taskId: event.taskId),
    );

    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (_) {
        final updatedTasks =
            currentState.tasks.where((t) => t.id != event.taskId).toList();
        emit(TaskOperationSuccess(
          message: 'Tarea eliminada',
          tasks: updatedTasks,
        ));
        emit(TaskLoaded(tasks: updatedTasks, filter: currentState.filter));
      },
    );
  }

  /// Handler: Completar tarea
  Future<void> _onCompleteTask(
    CompleteTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TaskLoaded) return;

    final task = currentState.tasks.cast<TaskEntity?>().firstWhere(
      (t) => t?.id == event.taskId,
      orElse: () => null,
    );

    if (task == null) {
      emit(TaskError('Tarea con id "${event.taskId}" no encontrada'));
      emit(currentState);
      return;
    }

    final completedTask = task.copyWith(
      status: TaskStatus.completed,
      completedAt: DateTime.now(),
    );

    add(UpdateTaskEvent(completedTask));
  }

  /// Handler: Filtrar tareas
  void _onFilterTasks(
    FilterTasksEvent event,
    Emitter<TaskState> emit,
  ) {
    final currentState = state;
    if (currentState is! TaskLoaded) return;

    emit(TaskLoaded(tasks: currentState.tasks, filter: event.status));
  }
}
