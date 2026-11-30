import '../../1_domain/entities/task_entity.dart';

class TaskModel {
  final String id;
  final String title;
  final String source;
  final String priority;
  final String? list;
  final String? section;
  final DateTime? dueDate;
  final bool recurring;
  final bool completed;

  const TaskModel({
    required this.id,
    required this.title,
    required this.source,
    required this.priority,
    required this.completed,
    this.list,
    this.section,
    this.dueDate,
    this.recurring = false,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    final dueDate = json['dueDate'] as String?;
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      source: json['source'] as String,
      priority: json['priority'] as String,
      list: json['list'] as String?,
      section: json['section'] as String?,
      dueDate: dueDate == null ? null : DateTime.tryParse(dueDate)?.toLocal(),
      recurring: json['recurring'] as bool? ?? false,
      completed: json['completed'] as bool,
    );
  }

  factory TaskModel.fromEntity(TaskEntity entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      source: entity.source,
      priority: entity.priority,
      list: entity.list,
      section: entity.section,
      dueDate: entity.dueDate,
      recurring: entity.recurring,
      completed: entity.completed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'source': source,
      'priority': priority,
      'list': list,
      'section': section,
      'dueDate': dueDate?.toIso8601String(),
      'recurring': recurring,
      'completed': completed,
    };
  }

  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      title: title,
      source: source,
      priority: priority,
      list: list,
      section: section,
      dueDate: dueDate,
      recurring: recurring,
      completed: completed,
    );
  }
}
