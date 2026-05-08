import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:widget_android_tasks/1_domain/entities/task_entity.dart';
import 'package:widget_android_tasks/1_domain/usecases/task/get_tasks_usecase.dart';
import 'package:widget_android_tasks/2_application/bloc/task/task_bloc.dart';
import 'package:widget_android_tasks/2_application/bloc/task/task_event.dart';
import 'package:widget_android_tasks/2_application/bloc/task/task_state.dart';
import 'package:widget_android_tasks/3_utils/errors/failures.dart';

class MockGetTasksUseCase extends Mock implements GetTasksUseCase {}

void main() {
  late TaskBloc bloc;
  late MockGetTasksUseCase mockGetTasks;

  final tTasks = <TaskEntity>[
    const TaskEntity(
      id: '1',
      title: 'Tarea A',
      source: 'reminders',
      priority: 'none',
      list: 'General',
      completed: false,
    ),
    const TaskEntity(
      id: '2',
      title: 'Tarea B',
      source: 'calendar',
      priority: 'high',
      list: 'Work',
      completed: true,
    ),
  ];

  setUp(() {
    mockGetTasks = MockGetTasksUseCase();
    bloc = TaskBloc(getTasksUseCase: mockGetTasks);
  });

  tearDown(() => bloc.close());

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

  group('TaskLoaded computed properties', () {
    test('pendingCount cuenta tareas no completadas', () {
      final state = TaskLoaded(tasks: tTasks);
      expect(state.pendingCount, 1);
    });

    test('completedCount cuenta tareas completadas', () {
      final state = TaskLoaded(tasks: tTasks);
      expect(state.completedCount, 1);
    });

    test('totalCount retorna el total de tareas', () {
      final state = TaskLoaded(tasks: tTasks);
      expect(state.totalCount, 2);
    });
  });
}
