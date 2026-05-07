import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:template_flutter_clean_arch/1_domain/entities/task_entity.dart';
import 'package:template_flutter_clean_arch/1_domain/usecases/task/create_task_usecase.dart';
import 'package:template_flutter_clean_arch/1_domain/usecases/task/delete_task_usecase.dart';
import 'package:template_flutter_clean_arch/1_domain/usecases/task/get_tasks_usecase.dart';
import 'package:template_flutter_clean_arch/1_domain/usecases/task/update_task_usecase.dart';
import 'package:template_flutter_clean_arch/2_application/bloc/task/task_bloc.dart';
import 'package:template_flutter_clean_arch/2_application/bloc/task/task_event.dart';
import 'package:template_flutter_clean_arch/2_application/bloc/task/task_state.dart';
import 'package:template_flutter_clean_arch/3_utils/errors/failures.dart';

class MockGetTasksUseCase extends Mock implements GetTasksUseCase {}

class MockCreateTaskUseCase extends Mock implements CreateTaskUseCase {}

class MockUpdateTaskUseCase extends Mock implements UpdateTaskUseCase {}

class MockDeleteTaskUseCase extends Mock implements DeleteTaskUseCase {}

void main() {
  late TaskBloc bloc;
  late MockGetTasksUseCase mockGetTasks;
  late MockCreateTaskUseCase mockCreateTask;
  late MockUpdateTaskUseCase mockUpdateTask;
  late MockDeleteTaskUseCase mockDeleteTask;

  setUp(() {
    mockGetTasks = MockGetTasksUseCase();
    mockCreateTask = MockCreateTaskUseCase();
    mockUpdateTask = MockUpdateTaskUseCase();
    mockDeleteTask = MockDeleteTaskUseCase();
    bloc = TaskBloc(
      getTasksUseCase: mockGetTasks,
      createTaskUseCase: mockCreateTask,
      updateTaskUseCase: mockUpdateTask,
      deleteTaskUseCase: mockDeleteTask,
    );
  });

  setUpAll(() {
    registerFallbackValue(
      TaskEntity(id: 'x', title: 'x', createdAt: DateTime(2024)),
    );
    registerFallbackValue(const CreateTaskParams(title: 'x'));
    registerFallbackValue(const DeleteTaskParams(taskId: 'x'));
  });

  tearDown(() => bloc.close());

  final tNow = DateTime(2024, 1, 15);
  final tTasks = <TaskEntity>[
    TaskEntity(id: '1', title: 'Tarea A', createdAt: tNow),
    TaskEntity(
      id: '2',
      title: 'Tarea B',
      status: TaskStatus.inProgress,
      createdAt: tNow,
    ),
  ];

  group('LoadTasksEvent', () {
    blocTest<TaskBloc, TaskState>(
      'emite [TaskLoading, TaskLoaded] cuando el usecase retorna tareas',
      build: () {
        when(() => mockGetTasks()).thenAnswer(
          (_) async => Right<Failure, List<TaskEntity>>(tTasks),
        );
        return bloc;
      },
      act: (b) => b.add(const LoadTasksEvent()),
      expect: () => [const TaskLoading(), TaskLoaded(tasks: tTasks)],
    );

    blocTest<TaskBloc, TaskState>(
      'emite [TaskLoading, TaskError] cuando el usecase retorna failure',
      build: () {
        when(() => mockGetTasks()).thenAnswer(
          (_) async => const Left<Failure, List<TaskEntity>>(
            NetworkFailure('Sin conexión'),
          ),
        );
        return bloc;
      },
      act: (b) => b.add(const LoadTasksEvent()),
      expect: () => [const TaskLoading(), const TaskError('Sin conexión')],
    );
  });

  group('CreateTaskEvent', () {
    blocTest<TaskBloc, TaskState>(
      'agrega la tarea nueva a la lista en estado TaskLoaded',
      build: () {
        final newTask = TaskEntity(id: '3', title: 'Nueva', createdAt: tNow);
        when(() => mockCreateTask(any())).thenAnswer(
          (_) async => Right<Failure, TaskEntity>(newTask),
        );
        return bloc;
      },
      seed: () => TaskLoaded(tasks: tTasks),
      act: (b) => b.add(const CreateTaskEvent(title: 'Nueva')),
      expect: () => [
        const TaskLoading(),
        isA<TaskOperationSuccess>(),
        isA<TaskLoaded>().having((s) => s.tasks.length, 'tasks.length', 3),
      ],
    );

    blocTest<TaskBloc, TaskState>(
      'emite [TaskLoading, TaskError, TaskLoaded-anterior] en caso de fallo',
      build: () {
        when(() => mockCreateTask(any())).thenAnswer(
          (_) async => const Left<Failure, TaskEntity>(
            DatabaseFailure('Error DB'),
          ),
        );
        return bloc;
      },
      seed: () => TaskLoaded(tasks: tTasks),
      act: (b) => b.add(const CreateTaskEvent(title: 'Falla')),
      expect: () => [
        const TaskLoading(),
        const TaskError('Error DB'),
        TaskLoaded(tasks: tTasks),
      ],
    );

    blocTest<TaskBloc, TaskState>(
      'no hace nada si el estado actual no es TaskLoaded',
      build: () => bloc,
      seed: () => const TaskLoading(),
      act: (b) => b.add(const CreateTaskEvent(title: 'Tarea')),
      expect: () => <TaskState>[],
    );
  });

  group('DeleteTaskEvent', () {
    blocTest<TaskBloc, TaskState>(
      'elimina la tarea con el id correcto de la lista',
      build: () {
        when(() => mockDeleteTask(any())).thenAnswer(
          (_) async => const Right<Failure, void>(null),
        );
        return bloc;
      },
      seed: () => TaskLoaded(tasks: tTasks),
      act: (b) => b.add(const DeleteTaskEvent('1')),
      expect: () => [
        isA<TaskOperationSuccess>(),
        isA<TaskLoaded>().having(
          (s) => s.tasks.map<String>((t) => t.id).toList(),
          'ids restantes',
          <String>['2'],
        ),
      ],
    );
  });

  group('FilterTasksEvent', () {
    blocTest<TaskBloc, TaskState>(
      'emite TaskLoaded con el filtro aplicado',
      build: () => bloc,
      seed: () => TaskLoaded(tasks: tTasks),
      act: (b) => b.add(const FilterTasksEvent(TaskStatus.pending)),
      expect: () => [TaskLoaded(tasks: tTasks, filter: TaskStatus.pending)],
    );

    blocTest<TaskBloc, TaskState>(
      'emite TaskLoaded sin filtro cuando se pasa null',
      build: () => bloc,
      seed: () => TaskLoaded(tasks: tTasks, filter: TaskStatus.pending),
      act: (b) => b.add(const FilterTasksEvent(null)),
      expect: () => [TaskLoaded(tasks: tTasks)],
    );
  });

  group('TaskLoaded computed properties', () {
    test('filteredTasks retorna todas las tareas cuando no hay filtro', () {
      final state = TaskLoaded(tasks: tTasks);
      expect(state.filteredTasks.length, 2);
    });

    test('filteredTasks retorna solo pending con filtro pending', () {
      final state = TaskLoaded(tasks: tTasks, filter: TaskStatus.pending);
      expect(
        state.filteredTasks.every((t) => t.status == TaskStatus.pending),
        isTrue,
      );
    });

    test('pendingCount cuenta correctamente', () {
      final state = TaskLoaded(tasks: tTasks);
      expect(state.pendingCount, 1);
    });

    test('inProgressCount cuenta correctamente', () {
      final state = TaskLoaded(tasks: tTasks);
      expect(state.inProgressCount, 1);
    });
  });
}
