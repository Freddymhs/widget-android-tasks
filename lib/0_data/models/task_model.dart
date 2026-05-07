import '../../1_domain/entities/task_entity.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Este archivo es un EJEMPLO. Reemplazalo con tu propio model.
//!
//! Para crear tu model:
//! 1. Copia este archivo y renombralo (ej: user_model.dart)
//! 2. Define fromJson(), toJson(), toEntity(), fromEntity()
//! 3. Elimina este archivo cuando termines
//! ═══════════════════════════════════════════════════════════════════════════

/// Modelo de datos para Task
///
/// Los Models son objetos de la capa de datos que saben como
/// serializarse/deserializarse de JSON y convertirse a/desde Entities.
///
/// Entity (domain) <-> Model (data) <-> JSON (API/DB)
class TaskModel {
  final String id;
  final String title;
  final String? description;
  final String status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final DateTime? dueDate;

  const TaskModel({
    required this.id,
    required this.title,
    this.description,
    required this.status,
    required this.createdAt,
    this.completedAt,
    this.dueDate,
  });

  /// Crea un Model desde JSON (API/DB response)
  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.parse(json['created_at'] as String),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
    );
  }

  /// Convierte a JSON (para enviar a API/DB)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
    };
  }

  /// Convierte Model a Entity (para usar en dominio)
  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      title: title,
      description: description,
      status: _parseStatus(status),
      createdAt: createdAt,
      completedAt: completedAt,
      dueDate: dueDate,
    );
  }

  /// Crea Model desde Entity (para guardar en API/DB)
  factory TaskModel.fromEntity(TaskEntity entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      status: entity.status.name,
      createdAt: entity.createdAt,
      completedAt: entity.completedAt,
      dueDate: entity.dueDate,
    );
  }

  /// Crea una copia con campos modificados
  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? status,
    DateTime? createdAt,
    DateTime? completedAt,
    DateTime? dueDate,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  /// Helper para parsear el status string a enum
  static TaskStatus _parseStatus(String status) {
    return TaskStatus.values.firstWhere(
      (e) => e.name == status,
      orElse: () => TaskStatus.pending,
    );
  }
}
