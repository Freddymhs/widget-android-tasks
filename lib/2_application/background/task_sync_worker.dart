import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../0_data/datasources/local/task_local_datasource.dart';
import '../../0_data/datasources/remote/task_remote_datasource.dart';
import '../../0_data/repositories/task_repository_impl.dart';
import '../../3_utils/app_constants.dart';
import '../../3_utils/config/env_config.dart';

/// Callback top-level requerido por WorkManager.
/// Corre en un isolate separado — debe ser una función global, no un método.
@pragma('vm:entry-point')
void workManagerDispatcher() {
  // WorkManager requiere esta llamada síncrona — executeTask inicia el worker
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName == AppConstants.workSyncTaskId) {
      await _syncTasks();
    }
    return true;
  });
}

/// Callback de home_widget: tap en el título y alarm de 2 min
/// (TaskRefreshReceiver.kt). Mismo sync que WorkManager: un solo
/// camino a la API.
@pragma('vm:entry-point')
Future<void> widgetRefreshCallback(Uri? _) => _syncTasks();

Future<void> _syncTasks() async {
  try {
    // Isolate aparte: el .env de main no existe aquí, y sin él no hay API key
    await EnvConfig.init();
    final prefs = await SharedPreferences.getInstance();
    final localDataSource = TaskLocalDataSourceImpl(sharedPreferences: prefs);
    final remoteDataSource = TaskRemoteDataSourceImpl();
    final repository = TaskRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
    );

    final result = await repository.getTasks();
    // fold de dartz no soporta callbacks async — extraer el Right manualmente
    if (result.isRight()) {
      final tasks = result.getOrElse(() => []);
      final tasksJson = jsonEncode(
        tasks
            .map((t) => {'id': t.id, 'title': t.title, 'completed': t.completed, 'source': t.source})
            .toList(),
      );
      await HomeWidget.saveWidgetData<String>(
        AppConstants.widgetDataKey,
        tasksJson,
      );
      await HomeWidget.updateWidget(name: AppConstants.widgetName);
    }
    // Si isLeft: sin conexión — no actualizar el widget
  } catch (e) {
    // Error en el background sync — no propagar (WorkManager reintentará)
    debugPrint('[TaskSyncWorker] error: $e');
  }
}
