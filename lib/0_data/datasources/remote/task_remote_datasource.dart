import 'package:uuid/uuid.dart';

import '../../../1_domain/entities/task_entity.dart';
import '../../models/task_model.dart';

//! ═══════════════════════════════════════════════════════════════════════════
//! DELETE - Este archivo es un EJEMPLO.
//! ═══════════════════════════════════════════════════════════════════════════

/// Interface del DataSource remoto para Tasks
///
/// DataSources remotos manejan la comunicacion con APIs externas.
/// Usan Supabase, REST APIs, GraphQL, etc.
abstract class TaskRemoteDataSource {
  /// Obtiene todas las tareas del servidor
  Future<List<TaskModel>> getTasks();

  /// Obtiene una tarea por ID
  Future<TaskModel> getTaskById(String id);

  /// Crea una nueva tarea
  Future<TaskModel> createTask(TaskModel task);

  /// Actualiza una tarea existente
  Future<TaskModel> updateTask(TaskModel task);

  /// Elimina una tarea
  Future<void> deleteTask(String id);
}

/// Implementacion mock del DataSource remoto
///
/// En produccion, esto usaria Supabase:
/// ```dart
/// class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
///   final SupabaseClient client;
///
///   @override
///   Future<List<TaskModel>> getTasks() async {
///     final response = await client.from('tasks').select();
///     return response.map((json) => TaskModel.fromJson(json)).toList();
///   }
/// }
/// ```
class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  // Mock data - simula una base de datos en memoria
  final List<TaskModel> _mockDatabase = [
    TaskModel(
      id: '1',
      title: 'Aprender Clean Architecture',
      description: 'Estudiar los principios de Clean Architecture en Flutter',
      status: TaskStatus.inProgress.name,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      dueDate: DateTime.now().add(const Duration(days: 5)),
    ),
    TaskModel(
      id: '2',
      title: 'Configurar Supabase',
      description: 'Crear proyecto en Supabase y configurar tablas',
      status: TaskStatus.pending.name,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      dueDate: DateTime.now().add(const Duration(days: 3)),
    ),
    TaskModel(
      id: '3',
      title: 'Implementar autenticacion',
      description: 'Agregar login con Google usando Supabase Auth',
      status: TaskStatus.pending.name,
      createdAt: DateTime.now(),
      dueDate: DateTime.now().add(const Duration(days: 7)),
    ),
  ];

  final _uuid = const Uuid();

  @override
  Future<List<TaskModel>> getTasks() async {
    // Simula latencia de red
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return List.from(_mockDatabase);
  }

  @override
  Future<TaskModel> getTaskById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _mockDatabase.firstWhere(
      (t) => t.id == id,
      orElse: () => throw Exception('Task not found'),
    );
  }

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final newTask = task.copyWith(id: _uuid.v4());
    _mockDatabase.add(newTask);
    return newTask;
  }

  @override
  Future<TaskModel> updateTask(TaskModel task) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final index = _mockDatabase.indexWhere((t) => t.id == task.id);
    if (index < 0) throw Exception('Task not found');
    _mockDatabase[index] = task;
    return task;
  }

  @override
  Future<void> deleteTask(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _mockDatabase.removeWhere((t) => t.id == id);
  }
}
