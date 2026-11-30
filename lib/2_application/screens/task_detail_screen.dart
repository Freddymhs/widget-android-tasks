import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../3_utils/daily_view_constants.dart';
import '../bloc/task/task_bloc.dart';
import '../bloc/task/task_state.dart';

class TaskDetailScreen extends StatelessWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        final task = state is TaskLoaded
            ? state.tasks.where((t) => t.id == taskId).firstOrNull
            : null;

        if (task == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detalle')),
            body: const Center(child: Text('Tarea no encontrada')),
          );
        }

        final estadoLabel =
            task.completed ? 'Completada' : 'Pendiente';

        return Scaffold(
          appBar: AppBar(title: const Text('Detalle')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text('Fuente: ${task.source}'),
                Text('Prioridad: ${task.priority}'),
                Text('Lista: ${task.list ?? DailyViewStrings.noList}'),
                Text('Estado: $estadoLabel'),
              ],
            ),
          ),
        );
      },
    );
  }
}
