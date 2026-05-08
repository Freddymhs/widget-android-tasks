# FASE 1: Dominio

**Status**: ✅ COMPLETADA
**Prioridad**: Alta
**Dependencias**: FASE_0

## Orden de ejecución

> Las tareas 1.A y 1.B son interdependientes: la entidad debe existir antes que el modelo.

1. Tarea 1.A — crea la entidad que 1.B y 1.C importan
2. Tarea 1.B — depende de 1.A (toEntity usa TaskEntity)
3. Tarea 1.C — depende de 1.A (usecase retorna List<TaskEntity>)
4. Tarea 1.D — independiente
5. Tarea 1.E — limpieza, independiente

## Tareas

### Tarea 1.A: Reemplazar task_entity.dart

- Archivo: `lib/1_domain/entities/task_entity.dart` (reemplazar contenido)
- Qué hacer:
  1. Eliminar `TaskStatus` enum y todos los campos del template
  2. Definir campos reales del endpoint: `id`, `title`, `source`, `priority`, `list`, `completed`
  3. Mantener `Equatable` y `copyWith`
  4. Eliminar el comentario `//! DELETE`

```dart
class TaskEntity extends Equatable {
  final String id;
  final String title;
  final String source;
  final String priority;
  final String list;
  final bool completed;
  // ...
}
```

### Tarea 1.B: Reemplazar task_model.dart

- Archivo: `lib/0_data/models/task_model.dart` (reemplazar contenido)
- Qué hacer:
  1. Definir campos que mapean 1:1 al JSON del endpoint
  2. Implementar `fromJson` con los campos: `id`, `title`, `source`, `priority`, `list`, `completed`
  3. Implementar `toEntity()` que convierte a `TaskEntity`
  4. Eliminar `toJson`, `fromEntity` y `copyWith` (app es solo lectura)
  5. Eliminar el comentario `//! DELETE`

### Tarea 1.C: Simplificar get_tasks_usecase.dart

- Archivo: `lib/1_domain/usecases/task/get_tasks_usecase.dart` (modificar)
- Qué hacer:
  1. Verificar que retorna `Either<Failure, List<TaskEntity>>`
  2. Eliminar `NoParams` si usa params — este usecase no necesita parámetros
  3. Referencia: `lib/1_domain/usecases/base_usecase.dart` para la interfaz base

### Tarea 1.D: Eliminar usecases de escritura

- Archivos a eliminar:
  - `lib/1_domain/usecases/task/create_task_usecase.dart`
  - `lib/1_domain/usecases/task/delete_task_usecase.dart`
  - `lib/1_domain/usecases/task/update_task_usecase.dart`
- Qué hacer: eliminar los 3 archivos (la app es solo lectura)

### Tarea 1.E: Actualizar app_constants.dart

- Archivo: `lib/3_utils/app_constants.dart` (modificar)
- Qué hacer: agregar constantes del widget al final de `AppConstants`:
  ```dart
  static const String tasksEndpoint = 'https://tasks.fmarcos.dev/api/v1/tasks';
  static const String widgetName = 'TaskWidget';
  static const String widgetDataKey = 'tasks_data';
  ```

## Criterios de Aceptación

- [ ] `TaskEntity` tiene exactamente los 6 campos del endpoint
- [ ] `TaskModel.fromJson` parsea correctamente el JSON real
- [ ] Solo existe `GetTasksUseCase` — los otros 3 eliminados
- [ ] `flutter analyze` sin errores
