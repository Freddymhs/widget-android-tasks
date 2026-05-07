import 'package:equatable/equatable.dart';

import '../../../1_domain/entities/task_entity.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Este archivo es un EJEMPLO de estados BLoC.
//! ═══════════════════════════════════════════════════════════════════════════

/// Base para todos los estados del TaskBloc
sealed class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class TaskInitial extends TaskState {
  const TaskInitial();
}

/// Estado: Cargando tareas
class TaskLoading extends TaskState {
  const TaskLoading();
}

/// Estado: Tareas cargadas exitosamente
class TaskLoaded extends TaskState {
  final List<TaskEntity> tasks;
  final TaskStatus? filter;

  const TaskLoaded({
    required this.tasks,
    this.filter,
  });

  /// Tareas filtradas segun el filtro actual
  List<TaskEntity> get filteredTasks {
    if (filter == null) return tasks;
    return tasks.where((t) => t.status == filter).toList();
  }

  /// Conteo de tareas pendientes
  int get pendingCount =>
      tasks.where((t) => t.status == TaskStatus.pending).length;

  /// Conteo de tareas en progreso
  int get inProgressCount =>
      tasks.where((t) => t.status == TaskStatus.inProgress).length;

  /// Conteo de tareas completadas
  int get completedCount =>
      tasks.where((t) => t.status == TaskStatus.completed).length;

  /// Total de tareas
  int get totalCount => tasks.length;

  /// Crea copia con campos modificados
  TaskLoaded copyWith({
    List<TaskEntity>? tasks,
    TaskStatus? filter,
  }) {
    return TaskLoaded(
      tasks: tasks ?? this.tasks,
      filter: filter ?? this.filter,
    );
  }

  @override
  List<Object?> get props => [tasks, filter];
}

/// Estado: Error al cargar/procesar tareas
class TaskError extends TaskState {
  final String message;

  const TaskError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Estado: Operacion exitosa (para mostrar snackbar)
class TaskOperationSuccess extends TaskState {
  final String message;
  final List<TaskEntity> tasks;

  const TaskOperationSuccess({
    required this.message,
    required this.tasks,
  });

  @override
  List<Object?> get props => [message, tasks];
}
