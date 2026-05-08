import 'package:equatable/equatable.dart';

class TaskEntity extends Equatable {
  final String id;
  final String title;
  final String source;
  final String priority;
  final String list;
  final bool completed;

  const TaskEntity({
    required this.id,
    required this.title,
    required this.source,
    required this.priority,
    required this.list,
    required this.completed,
  });

  TaskEntity copyWith({
    String? id,
    String? title,
    String? source,
    String? priority,
    String? list,
    bool? completed,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      source: source ?? this.source,
      priority: priority ?? this.priority,
      list: list ?? this.list,
      completed: completed ?? this.completed,
    );
  }

  @override
  List<Object?> get props => [id, title, source, priority, list, completed];
}
