import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../1_domain/entities/task_entity.dart';
import '../../3_utils/config/theme.dart';
import '../../3_utils/extensions/date_time_extensions.dart';
import '../bloc/task/task_bloc.dart';
import '../bloc/task/task_event.dart';
import '../bloc/task/task_state.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Esta pantalla es un EJEMPLO de navegacion con parametros.
//! ═══════════════════════════════════════════════════════════════════════════

/// Pantalla de detalle de una tarea
///
/// Ejemplo de como usar go_router con parametros de ruta.
/// La ruta es /task/:id y el ID se pasa como parametro.
class TaskDetailScreen extends StatelessWidget {
  final String taskId;

  const TaskDetailScreen({
    super.key,
    required this.taskId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        // Buscar la tarea en el estado actual
        TaskEntity? task;
        if (state is TaskLoaded) {
          task = state.tasks.where((t) => t.id == taskId).firstOrNull;
        }

        if (task == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detalle')),
            body: const Center(child: Text('Tarea no encontrada')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detalle de Tarea'),
            actions: [
              // Boton eliminar
              IconButton(
                onPressed: () => _showDeleteConfirmation(context, task!.id),
                icon: const Icon(Icons.delete),
                tooltip: 'Eliminar',
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titulo
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                ),

                const SizedBox(height: 16),

                // Status badge
                _StatusChip(status: task.status),

                const SizedBox(height: 24),

                // Descripcion
                if (task.description != null &&
                    task.description!.isNotEmpty) ...[
                  Text(
                    'Descripcion',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    task.description!,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                ],

                // Informacion de fechas
                _InfoSection(
                  title: 'Informacion',
                  items: [
                    _InfoItem(
                      icon: Icons.calendar_today,
                      label: 'Creada',
                      value: task.createdAt.toFormattedString(),
                    ),
                    if (task.dueDate != null)
                      _InfoItem(
                        icon: Icons.event,
                        label: 'Vence',
                        value: task.dueDate!.toFormattedString(),
                        isOverdue: task.isOverdue,
                      ),
                    if (task.completedAt != null)
                      _InfoItem(
                        icon: Icons.check_circle,
                        label: 'Completada',
                        value: task.completedAt!.toFormattedString(),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Boton de completar (si no esta completada)
          bottomNavigationBar: !task.isCompleted
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.read<TaskBloc>().add(CompleteTaskEvent(taskId));
                        context.pop();
                      },
                      icon: const Icon(Icons.check),
                      label: const Text('Marcar como completada'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, String id) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: const Text('Esta accion no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TaskBloc>().add(DeleteTaskEvent(id));
              Navigator.of(dialogContext).pop();
              context.pop(); // Volver a la lista
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

/// Chip de estado
class _StatusChip extends StatelessWidget {
  final TaskStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (status) {
      TaskStatus.pending => (AppColors.warning, 'Pendiente'),
      TaskStatus.inProgress => (AppColors.info, 'En progreso'),
      TaskStatus.completed => (AppColors.success, 'Completada'),
      TaskStatus.cancelled => (AppColors.error, 'Cancelada'),
    };

    return Chip(
      avatar: Icon(Icons.circle, size: 12, color: color),
      label: Text(label),
      backgroundColor: color.withOpacity(0.1),
    );
  }
}

/// Seccion de informacion
class _InfoSection extends StatelessWidget {
  final String title;
  final List<_InfoItem> items;

  const _InfoSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: item,
            )),
      ],
    );
  }
}

/// Item de informacion
class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isOverdue;

  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
    this.isOverdue = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isOverdue ? AppColors.error : null;

    return Row(
      children: [
        Icon(icon, size: 20, color: color ?? AppColors.getMutedForeground(context)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.getMutedForeground(context),
                  ),
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: color,
                    fontWeight: isOverdue ? FontWeight.bold : null,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}
