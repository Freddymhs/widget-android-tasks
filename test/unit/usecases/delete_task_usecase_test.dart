import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:template_flutter_clean_arch/1_domain/repositories/task_repository.dart';
import 'package:template_flutter_clean_arch/1_domain/usecases/task/delete_task_usecase.dart';
import 'package:template_flutter_clean_arch/3_utils/errors/failures.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late DeleteTaskUseCase useCase;
  late MockTaskRepository mockRepository;

  setUp(() {
    mockRepository = MockTaskRepository();
    useCase = DeleteTaskUseCase(mockRepository);
  });

  group('validación de entrada', () {
    test('retorna ValidationFailure cuando el taskId está vacío', () async {
      const params = DeleteTaskParams(taskId: '');

      final result = await useCase(params);

      expect(
        result,
        const Left<Failure, void>(
          ValidationFailure('El ID de la tarea es requerido'),
        ),
      );
      verifyNever(() => mockRepository.deleteTask(any()));
    });
  });

  group('eliminación exitosa', () {
    test(
      'retorna Right(null) cuando la tarea se elimina correctamente',
      () async {
        when(() => mockRepository.deleteTask('task-1')).thenAnswer(
          (_) async => const Right<Failure, void>(null),
        );
        const params = DeleteTaskParams(taskId: 'task-1');

        final result = await useCase(params);

        expect(result.isRight(), isTrue);
        verify(() => mockRepository.deleteTask('task-1')).called(1);
      },
    );

    test('propaga NotFoundFailure cuando la tarea no existe', () async {
      const failure = NotFoundFailure('Tarea no encontrada');
      when(() => mockRepository.deleteTask(any())).thenAnswer(
        (_) async => const Left<Failure, void>(failure),
      );
      const params = DeleteTaskParams(taskId: 'id-inexistente');

      final result = await useCase(params);

      expect(result, const Left<Failure, void>(failure));
    });
  });
}
