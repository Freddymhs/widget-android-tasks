import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../3_utils/errors/exceptions.dart';
import '../../models/task_model.dart';

const String _kCacheKey = 'cached_tasks';

abstract class TaskLocalDataSource {
  Future<List<TaskModel>> getCachedTasks();
  Future<void> cacheTasks(List<TaskModel> tasks);
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  final SharedPreferences sharedPreferences;

  TaskLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<List<TaskModel>> getCachedTasks() async {
    final jsonString = sharedPreferences.getString(_kCacheKey);
    if (jsonString == null) {
      throw CacheException(message: 'No hay datos en caché');
    }
    final jsonList = jsonDecode(jsonString) as List<dynamic>;
    return jsonList
        .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> cacheTasks(List<TaskModel> tasks) async {
    final jsonList = tasks
        .map(
          (t) => {
            'id': t.id,
            'title': t.title,
            'source': t.source,
            'priority': t.priority,
            'list': t.list,
            'completed': t.completed,
          },
        )
        .toList();
    await sharedPreferences.setString(_kCacheKey, jsonEncode(jsonList));
  }
}
