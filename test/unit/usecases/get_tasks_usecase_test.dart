import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:template_flutter_clean_arch/1_domain/entities/task_entity.dart';
import 'package:template_flutter_clean_arch/1_domain/repositories/task_repository.dart';
import 'package:template_flutter_clean_arch/1_domain/usecases/task/get_tasks_usecase.dart';
import 'package:template_flutter_clean_arch/3_utils/errors/failures.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late GetTasksUseCase useCase;
  late MockTaskRepository mockRepository;

  setUp(() {
    mockRepository = MockTaskRepository();
    useCase = GetTasksUseCase(mockRepository);
  });

  final tNow = DateTime(2024, 1, 15);
  final tTasks = <TaskEntity>[
    TaskEntity(id: '1', title: 'Task A', createdAt: tNow),
    TaskEntity(id: '2', title: 'Task B', createdAt: tNow),
  ];

  test('retorna lista de tareas cuando el repository responde OK', () async {
    when(() => mockRepository.getTasks()).thenAnswer(
      (_) async => Right<Failure, List<TaskEntity>>(tTasks),
    );

    final result = await useCase();

    expect(result, Right<Failure, List<TaskEntity>>(tTasks));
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
