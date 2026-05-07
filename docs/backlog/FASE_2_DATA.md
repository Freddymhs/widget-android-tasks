# FASE 2: Capa Data

**Status**: ⏸️ PENDIENTE
**Prioridad**: Alta
**Dependencias**: FASE_1

## Tareas

### Tarea 2.A: Reemplazar task_remote_datasource.dart

- Archivo: `lib/0_data/datasources/remote/task_remote_datasource.dart` (reemplazar contenido)
- Qué hacer:
  1. Eliminar todo código Supabase
  2. Implementar `getTasks()` con `http.get(Uri.parse(AppConstants.tasksEndpoint))`
  3. Parsear la respuesta JSON como `List<TaskModel>`
  4. Lanzar `ServerException` si el status code no es 200
  5. Interfaz: `abstract class TaskRemoteDataSource { Future<List<TaskModel>> getTasks(); }`

```dart
// Estructura esperada de la impl:
Future<List<TaskModel>> getTasks() async {
  final response = await http.get(Uri.parse(AppConstants.tasksEndpoint));
  if (response.statusCode != 200) throw ServerException();
  final List<dynamic> json = jsonDecode(response.body);
  return json.map((e) => TaskModel.fromJson(e)).toList();
}
```

### Tarea 2.B: Reemplazar task_local_datasource.dart

- Archivo: `lib/0_data/datasources/local/task_local_datasource.dart` (reemplazar contenido)
- Qué hacer:
  1. Usar `SharedPreferences` para guardar/leer la lista de tareas como JSON string
  2. Métodos: `cacheTasks(List<TaskModel>)` y `getCachedTasks()`
  3. Lanzar `CacheException` si no hay datos en caché

### Tarea 2.C: Adaptar task_repository_impl.dart

- Archivo: `lib/0_data/repositories/task_repository_impl.dart` (modificar)
- Qué hacer:
  1. Eliminar métodos de escritura (create, update, delete)
  2. `getTasks()`: intentar remoto primero → si falla → retornar caché → si no hay caché → `Left(ServerFailure)`
  3. Al obtener datos remotos exitosamente → guardar en caché antes de retornar
  4. Referencia de la interfaz: `lib/1_domain/repositories/task_repository.dart`

## Criterios de Aceptación

- [ ] `getTasks()` retorna datos del endpoint real al llamarlo
- [ ] Si el endpoint falla, retorna datos cacheados (offline-first básico)
- [ ] `flutter analyze` sin errores en la capa 0_data
