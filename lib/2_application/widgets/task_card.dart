import 'package:flutter/material.dart';

import '../../1_domain/entities/task_entity.dart';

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
      title: Row(
        children: [
          _SourceIcon(source: task.source),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              task.title,
              style: task.completed
                  ? const TextStyle(decoration: TextDecoration.lineThrough)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceIcon extends StatelessWidget {
  final String source;

  const _SourceIcon({required this.source});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (source) {
      'todoist' => (Icons.event_available_rounded, const Color(0xFFDB4035)),
      'reminders' => (Icons.notifications_rounded, const Color(0xFF3478F6)),
      _ => (Icons.circle, Colors.grey),
    };

    return Icon(icon, size: 14, color: color);
  }
}
