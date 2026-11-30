import 'package:equatable/equatable.dart';

class TaskEntity extends Equatable {
  final String id;
  final String title;
  final String source;
  final String priority;
  final String? list;
  final String? section;
  final DateTime? dueDate;
  final bool recurring;
  final bool completed;

  const TaskEntity({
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

  TaskEntity copyWith({
    String? id,
    String? title,
    String? source,
    String? priority,
    String? list,
    String? section,
    DateTime? dueDate,
    bool? recurring,
    bool? completed,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      source: source ?? this.source,
      priority: priority ?? this.priority,
      list: list ?? this.list,
      section: section ?? this.section,
      dueDate: dueDate ?? this.dueDate,
      recurring: recurring ?? this.recurring,
      completed: completed ?? this.completed,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        source,
        priority,
        list,
        section,
        dueDate,
        recurring,
        completed,
      ];
}
