import '../../models/task_model.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Este archivo es un EJEMPLO.
//! ═══════════════════════════════════════════════════════════════════════════

/// Interface del DataSource local para Tasks
///
/// DataSources locales manejan el almacenamiento en cache/offline.
/// Usan SharedPreferences, Hive, SQLite, etc.
abstract class TaskLocalDataSource {
  /// Obtiene tareas del cache local
  Future<List<TaskModel>> getCachedTasks();

  /// Guarda tareas en cache local
  Future<void> cacheTasks(List<TaskModel> tasks);

  /// Guarda una tarea en cache
  Future<void> cacheTask(TaskModel task);

  /// Obtiene una tarea del cache por ID
  Future<TaskModel?> getCachedTask(String id);

  /// Elimina una tarea del cache
  Future<void> removeCachedTask(String id);

  /// Limpia todo el cache
  Future<void> clearCache();

  /// Verifica si el cache es valido (no expirado)
  Future<bool> isCacheValid();
}

/// Implementacion mock del DataSource local
///
/// En produccion, esto usaria Hive o SharedPreferences.
/// Este mock usa una lista en memoria para demostrar el patron.
class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  final List<TaskModel> _cache = [];
  DateTime? _lastCacheTime;
  static const _cacheValidityDuration = Duration(minutes: 5);

  @override
  Future<List<TaskModel>> getCachedTasks() async {
    return List.from(_cache);
  }

  @override
  Future<void> cacheTasks(List<TaskModel> tasks) async {
    _cache
      ..clear()
      ..addAll(tasks);
    _lastCacheTime = DateTime.now();
  }

  @override
  Future<void> cacheTask(TaskModel task) async {
    final index = _cache.indexWhere((t) => t.id == task.id);
    if (index >= 0) {
      _cache[index] = task;
    } else {
      _cache.add(task);
    }
  }

  @override
  Future<TaskModel?> getCachedTask(String id) async {
    try {
      return _cache.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> removeCachedTask(String id) async {
    _cache.removeWhere((t) => t.id == id);
  }

  @override
  Future<void> clearCache() async {
    _cache.clear();
    _lastCacheTime = null;
  }

  @override
  Future<bool> isCacheValid() async {
    if (_lastCacheTime == null) return false;
    return DateTime.now().difference(_lastCacheTime!) < _cacheValidityDuration;
  }
}
