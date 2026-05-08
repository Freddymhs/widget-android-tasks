import '../../1_domain/entities/task_entity.dart';

class TaskModel {
  final String id;
  final String title;
  final String source;
  final String priority;
  final String list;
  final bool completed;

  const TaskModel({
    required this.id,
    required this.title,
    required this.source,
    required this.priority,
    required this.list,
    required this.completed,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      source: json['source'] as String,
      priority: json['priority'] as String,
      list: json['list'] as String,
      completed: json['completed'] as bool,
    );
  }

  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      title: title,
      source: source,
      priority: priority,
      list: list,
      completed: completed,
    );
  }
}
