# FASE 3: Aplicación Flutter

**Status**: ⏸️ PENDIENTE
**Prioridad**: Alta
**Dependencias**: FASE_2

## Orden de ejecución

1. Tarea 3.A — simplifica estados/eventos primero (3.B los importa)
2. Tarea 3.B — depende de 3.A
3. Tarea 3.C — depende de 3.B
4. Tarea 3.D — independiente (DI, al final)

## Tareas

### Tarea 3.A: Simplificar task_event.dart y task_state.dart

- Archivos: `lib/2_application/bloc/task/task_event.dart` y `task_state.dart` (modificar)
- Qué hacer en `task_event.dart`:
  - Dejar solo `LoadTasksEvent` — eliminar Create, Update, Delete, Complete, Filter events
- Qué hacer en `task_state.dart`:
  - Dejar: `TaskInitial`, `TaskLoading`, `TaskLoaded(List<TaskEntity> tasks)`, `TaskError(String message)`
  - Eliminar: `TaskOperationSuccess`, filtros, y cualquier estado de escritura
  - `TaskLoaded` no necesita `filter` — el backend ya filtra

### Tarea 3.B: Simplificar task_bloc.dart

- Archivo: `lib/2_application/bloc/task/task_bloc.dart` (reemplazar contenido)
- Qué hacer:
  1. Solo depender de `GetTasksUseCase`
  2. Solo manejar `LoadTasksEvent` → `_onLoadTasks`
  3. Eliminar handlers de create, update, delete, complete, filter
  4. Eliminar el comentario `//! DELETE`

### Tarea 3.C: Simplificar task_home_screen.dart

- Archivo: `lib/2_application/screens/task_home_screen.dart` (modificar)
- Qué hacer:
  1. Disparar `LoadTasksEvent` en `initState`
  2. Mostrar `ListView` con el `title` de cada tarea en `TaskLoaded`
  3. Mostrar indicador de carga en `TaskLoading`
  4. Mostrar mensaje de error en `TaskError`
  5. Esta pantalla es secundaria (debug) — no necesita ser perfecta visualmente

### Tarea 3.D: Actualizar injection_container.dart

- Archivo: `lib/injection_container.dart` (modificar)
- Qué hacer:
  1. Eliminar `await SupabaseConfig.init()`
  2. Eliminar registros de `CreateTaskUseCase`, `UpdateTaskUseCase`, `DeleteTaskUseCase`
  3. `TaskBloc` solo recibe `getTasksUseCase`
  4. Eliminar imports de Supabase y usecases eliminados

## Criterios de Aceptación

- [ ] `flutter run` arranca sin errores
- [ ] La pantalla principal muestra la lista de tareas del endpoint
- [ ] `flutter analyze` sin warnings
