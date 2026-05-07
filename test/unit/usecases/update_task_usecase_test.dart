import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:template_flutter_clean_arch/1_domain/entities/task_entity.dart';
import 'package:template_flutter_clean_arch/1_domain/repositories/task_repository.dart';
import 'package:template_flutter_clean_arch/1_domain/usecases/task/update_task_usecase.dart';
import 'package:template_flutter_clean_arch/3_utils/errors/failures.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late UpdateTaskUseCase useCase;
  late MockTaskRepository mockRepository;

  setUp(() {
    mockRepository = MockTaskRepository();
    useCase = UpdateTaskUseCase(mockRepository);
  });

  setUpAll(() {
    registerFallbackValue(
      TaskEntity(id: 'x', title: 'x', createdAt: DateTime(2024)),
    );
  });

  final tTask = TaskEntity(
    id: 'task-1',
    title: 'Tarea existente',
    status: TaskStatus.inProgress,
    createdAt: DateTime(2024, 1, 10),
  );

  group('validación de entrada', () {
    test('retorna ValidationFailure cuando el título está vacío', () async {
      final taskSinTitulo = tTask.copyWith(title: '');

      final result = await useCase(taskSinTitulo);

      expect(
        result,
        const Left<Failure, TaskEntity>(
          ValidationFailure('El titulo no puede estar vacio'),
        ),
      );
      verifyNever(() => mockRepository.updateTask(any()));
    });

    test('retorna ValidationFailure cuando el ID está vacío', () async {
      final taskSinId = TaskEntity(
        id: '',
        title: 'Título válido',
        createdAt: DateTime(2024),
      );

      final result = await useCase(taskSinId);

      expect(
        result,
        const Left<Failure, TaskEntity>(
          ValidationFailure('El ID de la tarea es requerido'),
        ),
      );
      verifyNever(() => mockRepository.updateTask(any()));
    });
  });

  group('actualización exitosa', () {
    test(
      'retorna la tarea actualizada cuando el repository responde OK',
      () async {
        when(() => mockRepository.updateTask(tTask)).thenAnswer(
          (_) async => Right<Failure, TaskEntity>(tTask),
        );

        final result = await useCase(tTask);

        expect(result, Right<Failure, TaskEntity>(tTask));
        verify(() => mockRepository.updateTask(tTask)).called(1);
      },
    );

    test('propaga DatabaseFailure cuando el repository falla', () async {
      const failure = DatabaseFailure('Error al guardar');
      when(() => mockRepository.updateTask(any())).thenAnswer(
        (_) async => const Left<Failure, TaskEntity>(failure),
      );

      final result = await useCase(tTask);

      expect(result, const Left<Failure, TaskEntity>(failure));
    });
  });
}
