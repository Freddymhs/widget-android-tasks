import 'package:equatable/equatable.dart';

import '../../../1_domain/entities/task_entity.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Este archivo es un EJEMPLO de eventos BLoC.
//! ═══════════════════════════════════════════════════════════════════════════

/// Base para todos los eventos del TaskBloc
sealed class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

/// Evento: Cargar todas las tareas
class LoadTasksEvent extends TaskEvent {
  const LoadTasksEvent();
}

/// Evento: Crear nueva tarea
class CreateTaskEvent extends TaskEvent {
  final String title;
  final String? description;
  final DateTime? dueDate;

  const CreateTaskEvent({
    required this.title,
    this.description,
    this.dueDate,
  });

  @override
  List<Object?> get props => [title, description, dueDate];
}

/// Evento: Actualizar tarea existente
class UpdateTaskEvent extends TaskEvent {
  final TaskEntity task;

  const UpdateTaskEvent(this.task);

  @override
  List<Object?> get props => [task];
}

/// Evento: Eliminar tarea
class DeleteTaskEvent extends TaskEvent {
  final String taskId;

  const DeleteTaskEvent(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

/// Evento: Marcar tarea como completada
class CompleteTaskEvent extends TaskEvent {
  final String taskId;

  const CompleteTaskEvent(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

/// Evento: Filtrar tareas por estado
class FilterTasksEvent extends TaskEvent {
  final TaskStatus? status;

  const FilterTasksEvent(this.status);

  @override
  List<Object?> get props => [status];
}
