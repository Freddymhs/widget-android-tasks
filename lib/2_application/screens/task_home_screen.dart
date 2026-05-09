import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/task/task_bloc.dart';
import '../bloc/task/task_event.dart';
import '../bloc/task/task_state.dart';
import '../widgets/loading_widget.dart';
import '../widgets/task_card.dart';

class TaskHomeScreen extends StatelessWidget {
  const TaskHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Tareas'),
        actions: [
          BlocBuilder<TaskBloc, TaskState>(
            builder: (context, state) => IconButton(
              icon: state is TaskLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
              onPressed: state is TaskLoading
                  ? null
                  : () => context.read<TaskBloc>().add(const LoadTasksEvent()),
            ),
          ),
        ],
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          return switch (state) {
            TaskInitial() => const _AutoLoad(child: LoadingWidget()),
            TaskLoading() => const LoadingWidget(),
            TaskError(:final message) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(message),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<TaskBloc>().add(const LoadTasksEvent()),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            TaskLoaded(:final tasks) => tasks.isEmpty
                ? const Center(child: Text('No hay tareas'))
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (_, i) => TaskCard(task: tasks[i]),
                  ),
          };
        },
      ),
    );
  }
}

class _AutoLoad extends StatefulWidget {
  final Widget child;

  const _AutoLoad({required this.child});

  @override
  State<_AutoLoad> createState() => _AutoLoadState();
}

class _AutoLoadState extends State<_AutoLoad> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskBloc>().add(const LoadTasksEvent());
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
