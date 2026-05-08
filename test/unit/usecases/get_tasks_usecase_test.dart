import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:widget_android_tasks/1_domain/entities/task_entity.dart';
import 'package:widget_android_tasks/1_domain/repositories/task_repository.dart';
import 'package:widget_android_tasks/1_domain/usecases/task/get_tasks_usecase.dart';
import 'package:widget_android_tasks/3_utils/errors/failures.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late GetTasksUseCase useCase;
  late MockTaskRepository mockRepository;

  setUp(() {
    mockRepository = MockTaskRepository();
    useCase = GetTasksUseCase(mockRepository);
  });

  const tTasks = <TaskEntity>[
    TaskEntity(
      id: '1',
      title: 'Task A',
      source: 'reminders',
      priority: 'none',
      list: 'General',
      completed: false,
    ),
    TaskEntity(
      id: '2',
      title: 'Task B',
      source: 'calendar',
      priority: 'high',
      list: 'Work',
      completed: true,
    ),
  ];

  test('retorna lista de tareas cuando el repository responde OK', () async {
    when(() => mockRepository.getTasks()).thenAnswer(
      (_) async => const Right<Failure, List<TaskEntity>>(tTasks),
    );

    final result = await useCase();

    expect(result, const Right<Failure, List<TaskEntity>>(tTasks));
    verify(() => mockRepository.getTasks()).called(1);
  });

  test(
    'retorna NetworkFailure cuando el repository falla por red',
    () async {
      const failure = NetworkFailure('Sin conexión');
      when(() => mockRepository.getTasks()).thenAnswer(
        (_) async => const Left<Failure, List<TaskEntity>>(failure),
      );

      final result = await useCase();

      expect(result, const Left<Failure, List<TaskEntity>>(failure));
      verify(() => mockRepository.getTasks()).called(1);
    },
  );

  test('llama al repository exactamente una vez', () async {
    when(() => mockRepository.getTasks()).thenAnswer(
      (_) async => const Right<Failure, List<TaskEntity>>([]),
    );

    await useCase();

    verify(() => mockRepository.getTasks()).called(1);
    verifyNoMoreInteractions(mockRepository);
  });
}
