import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../1_domain/entities/task_entity.dart';
import '../../3_utils/config/router_config.dart';
import '../../3_utils/config/theme.dart';
import '../../3_utils/extensions/date_time_extensions.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Este widget es un EJEMPLO.
//! ═══════════════════════════════════════════════════════════════════════════

/// Card para mostrar una tarea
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
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () => context.push(AppRoutes.taskDetailPath(task.id)),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Titulo + Status badge
              Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                    ),
                  ),
                  _StatusBadge(status: task.status),
                ],
              ),

              // Descripcion (si existe)
              if (task.description != null && task.description!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  task.description!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.getMutedForeground(context),
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              const SizedBox(height: 12),

              // Footer: Fecha + Acciones
              Row(
                children: [
                  // Fecha de vencimiento
                  if (task.dueDate != null) ...[
                    Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: task.isOverdue
                          ? AppColors.error
                          : AppColors.getMutedForeground(context),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      task.dueDate!.toRelativeString(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: task.isOverdue
                                ? AppColors.error
                                : AppColors.getMutedForeground(context),
                          ),
                    ),
                  ],

                  const Spacer(),

                  // Boton completar
                  if (!task.isCompleted && onComplete != null)
                    IconButton(
                      onPressed: onComplete,
                      icon: const Icon(Icons.check_circle_outline),
                      color: AppColors.success,
                      tooltip: 'Completar',
                    ),

                  // Boton eliminar
                  if (onDelete != null)
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline),
                      color: AppColors.error,
                      tooltip: 'Eliminar',
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Badge que muestra el estado de la tarea
class _StatusBadge extends StatelessWidget {
  final TaskStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (status) {
      TaskStatus.pending => (AppColors.warning, 'Pendiente'),
      TaskStatus.inProgress => (AppColors.info, 'En progreso'),
      TaskStatus.completed => (AppColors.success, 'Completada'),
      TaskStatus.cancelled => (AppColors.error, 'Cancelada'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
