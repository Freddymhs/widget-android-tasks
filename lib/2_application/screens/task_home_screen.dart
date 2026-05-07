import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../1_domain/entities/task_entity.dart';
import '../../3_utils/app_constants.dart';
import '../../3_utils/config/theme.dart';
import '../bloc/task/task_bloc.dart';
import '../bloc/task/task_event.dart';
import '../bloc/task/task_state.dart';
import '../bloc/theme/theme_cubit.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/task_card.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Esta pantalla es un EJEMPLO.
//! ═══════════════════════════════════════════════════════════════════════════

/// Pantalla principal que muestra la lista de tareas
class TaskHomeScreen extends StatelessWidget {
  const TaskHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Tareas'),
        actions: [
          // Boton para cambiar tema
          IconButton(
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
            icon: Icon(
              context.watch<ThemeCubit>().state.isDarkMode
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            tooltip: 'Cambiar tema',
          ),
        ],
      ),
      body: BlocConsumer<TaskBloc, TaskState>(
        listener: (context, state) {
          // Mostrar snackbar en operaciones exitosas
          if (state is TaskOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          // Mostrar snackbar en errores
          if (state is TaskError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          return switch (state) {
            TaskInitial() => const _InitialView(),
            TaskLoading() => const LoadingWidget(message: 'Cargando tareas...'),
            TaskError() => ErrorDisplayWidget(
                message: state.message,
                onRetry: () =>
                    context.read<TaskBloc>().add(const LoadTasksEvent()),
              ),
            TaskLoaded() => _LoadedView(state: state),
            TaskOperationSuccess() => _LoadedView(
                state: TaskLoaded(tasks: state.tasks),
              ),
          };
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateTaskDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Muestra el dialogo para crear una nueva tarea
  void _showCreateTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nueva Tarea'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Titulo',
                hintText: 'Ingresa el titulo de la tarea',
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripcion (opcional)',
                hintText: 'Ingresa una descripcion',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isNotEmpty) {
                context.read<TaskBloc>().add(
                      CreateTaskEvent(
                        title: titleController.text.trim(),
                        description: descriptionController.text.trim().isEmpty
                            ? null
                            : descriptionController.text.trim(),
                      ),
                    );
                Navigator.of(dialogContext).pop();
              }
            },
            child: const Text('Crear'),
          ),
        ],
      ),
    );
  }
}

/// Vista inicial - invita a cargar las tareas
class _InitialView extends StatelessWidget {
  const _InitialView();

  @override
  Widget build(BuildContext context) {
    // Cargar tareas automaticamente al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskBloc>().add(const LoadTasksEvent());
    });

    return const LoadingWidget(message: 'Iniciando...');
  }
}

/// Vista cuando las tareas estan cargadas
class _LoadedView extends StatelessWidget {
  final TaskLoaded state;

  const _LoadedView({required this.state});

  @override
  Widget build(BuildContext context) {
    final tasks = state.filteredTasks;

    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_alt,
              size: 80,
              color: AppColors.getMutedForeground(context),
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.emptyTasks,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.emptyTasksSubtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.getMutedForeground(context),
                  ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Filtros
        _FilterChips(currentFilter: state.filter, state: state),

        // Lista de tareas
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              context.read<TaskBloc>().add(const LoadTasksEvent());
            },
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return TaskCard(
                  task: task,
                  onComplete: () {
                    context.read<TaskBloc>().add(CompleteTaskEvent(task.id));
                  },
                  onDelete: () {
                    _showDeleteConfirmation(context, task.id);
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(BuildContext context, String taskId) {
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
              context.read<TaskBloc>().add(DeleteTaskEvent(taskId));
              Navigator.of(dialogContext).pop();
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

/// Chips para filtrar tareas por estado
class _FilterChips extends StatelessWidget {
  final TaskStatus? currentFilter;
  final TaskLoaded state;

  const _FilterChips({required this.currentFilter, required this.state});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _FilterChip(
            label: 'Todas (${state.totalCount})',
            isSelected: currentFilter == null,
            onTap: () =>
                context.read<TaskBloc>().add(const FilterTasksEvent(null)),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Pendientes (${state.pendingCount})',
            isSelected: currentFilter == TaskStatus.pending,
            onTap: () => context
                .read<TaskBloc>()
                .add(const FilterTasksEvent(TaskStatus.pending)),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'En progreso (${state.inProgressCount})',
            isSelected: currentFilter == TaskStatus.inProgress,
            onTap: () => context
                .read<TaskBloc>()
                .add(const FilterTasksEvent(TaskStatus.inProgress)),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Completadas (${state.completedCount})',
            isSelected: currentFilter == TaskStatus.completed,
            onTap: () => context
                .read<TaskBloc>()
                .add(const FilterTasksEvent(TaskStatus.completed)),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
    );
  }
}
