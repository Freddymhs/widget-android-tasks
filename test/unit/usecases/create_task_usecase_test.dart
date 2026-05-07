import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:template_flutter_clean_arch/1_domain/entities/task_entity.dart';
import 'package:template_flutter_clean_arch/1_domain/repositories/task_repository.dart';
import 'package:template_flutter_clean_arch/1_domain/usecases/task/create_task_usecase.dart';
import 'package:template_flutter_clean_arch/3_utils/errors/failures.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late CreateTaskUseCase useCase;
  late MockTaskRepository mockRepository;

  setUp(() {
    mockRepository = MockTaskRepository();
    useCase = CreateTaskUseCase(mockRepository);
  });

  setUpAll(() {
    registerFallbackValue(
      TaskEntity(id: '', title: '', createdAt: DateTime(2024)),
    );
  });

  final tNow = DateTime(2024, 1, 15);
  final tCreatedTask = TaskEntity(
    id: 'uuid-1',
    title: 'Nueva tarea',
    createdAt: tNow,
  );

  group('validación de entrada', () {
    test('retorna ValidationFailure cuando el título está vacío', () async {
      const params = CreateTaskParams(title: '');

      final result = await useCase(params);

      expect(
        result,
        const Left<Failure, TaskEntity>(
          ValidationFailure('El titulo no puede estar vacio'),
        ),
      );
      verifyNever(() => mockRepository.createTask(any()));
    });

    test(
      'retorna ValidationFailure cuando el título es solo espacios',
      () async {
        const params = CreateTaskParams(title: '   ');

        final result = await useCase(params);

        expect(
          result,
          const Left<Failure, TaskEntity>(
            ValidationFailure('El titulo no puede estar vacio'),
          ),
        );
        verifyNever(() => mockRepository.createTask(any()));
      },
    );
  });

  group('creación exitosa', () {
    test(
      'llama al repository con la entidad correcta y retorna la tarea',
      () async {
        when(() => mockRepository.createTask(any())).thenAnswer(
          (_) async => Right<Failure, TaskEntity>(tCreatedTask),
        );
        const params = CreateTaskParams(title: 'Nueva tarea');

        final result = await useCase(params);

        expect(result, Right<Failure, TaskEntity>(tCreatedTask));
        verify(() => mockRepository.createTask(any())).called(1);
      },
    );

    test('trimea el título antes de enviarlo al repository', () async {
      when(() => mockRepository.createTask(any())).thenAnswer(
        (_) async => Right<Failure, TaskEntity>(tCreatedTask),
      );
      const params = CreateTaskParams(title: '  Nueva tarea  ');

      await useCase(params);

      final captured =
          verify(() => mockRepository.createTask(captureAny())).captured;
      final entity = captured.first as TaskEntity;
      expect(entity.title, 'Nueva tarea');
    });

    test('propaga DatabaseFailure cuando el repository falla', () async {
      const failure = DatabaseFailure('Error de base de datos');
      when(() => mockRepository.createTask(any())).thenAnswer(
        (_) async => const Left<Failure, TaskEntity>(failure),
      );
      const params = CreateTaskParams(title: 'Tarea válida');

      final result = await useCase(params);

      expect(result, const Left<Failure, TaskEntity>(failure));
    });
  });
}
