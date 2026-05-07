import 'package:equatable/equatable.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Este archivo es un EJEMPLO. Reemplazalo con tu propia entidad.
//!
//! Para crear tu entidad:
//! 1. Copia este archivo y renombralo (ej: user_entity.dart)
//! 2. Cambia TaskEntity por tu entidad (ej: UserEntity)
//! 3. Define tus propiedades
//! 4. Elimina este archivo cuando termines
//! ═══════════════════════════════════════════════════════════════════════════

/// Estados posibles de una tarea
enum TaskStatus {
  pending,
  inProgress,
  completed,
  cancelled,
}

/// Entidad de Tarea (Task) - Capa de dominio
///
/// Las entidades son objetos de negocio puros, sin dependencias de frameworks.
/// Usan Equatable para comparacion por valor (no por referencia).
class TaskEntity extends Equatable {
  final String id;
  final String title;
  final String? description;
  final TaskStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final DateTime? dueDate;

  const TaskEntity({
    required this.id,
    required this.title,
    this.description,
    this.status = TaskStatus.pending,
    required this.createdAt,
    this.completedAt,
    this.dueDate,
  });

  /// Verifica si la tarea esta completada
  bool get isCompleted => status == TaskStatus.completed;

  /// Verifica si la tarea esta pendiente
  bool get isPending => status == TaskStatus.pending;

  /// Verifica si la tarea esta en progreso
  bool get isInProgress => status == TaskStatus.inProgress;

  /// Verifica si la tarea esta vencida
  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  /// Crea una copia con los campos modificados
  TaskEntity copyWith({
    String? id,
    String? title,
    String? description,
    TaskStatus? status,
    DateTime? createdAt,
    DateTime? completedAt,
    DateTime? dueDate,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        status,
        createdAt,
        completedAt,
        dueDate,
      ];
}
