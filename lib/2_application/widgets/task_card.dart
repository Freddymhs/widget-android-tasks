import 'package:flutter/material.dart';

import '../../1_domain/entities/task_entity.dart';

//! DELETE — rediseñar en FASE_3 para UI definitiva del widget

class TaskCard extends StatelessWidget {
  final TaskEntity task;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;

  const TaskCard({
    super.key,
    required this.task,
    this.onComplete,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        task.completed ? Icons.check_circle : Icons.radio_button_unchecked,
        color: task.completed ? Colors.green : Colors.grey,
      ),
      title: Text(
        task.title,
        style: task.completed
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Text('${task.source} · ${task.priority}'),
    );
  }
}
