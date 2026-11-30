import 'dart:convert';
import 'dart:io';

import 'package:home_widget/home_widget.dart';

import '../../1_domain/entities/task_entity.dart';
import '../../3_utils/app_constants.dart';

/// Entrega las tareas al widget de la pantalla de inicio. Solo Android: en
/// otras plataformas el plugin no existe.
Future<void> publishTasksToHomeWidget(
  List<TaskEntity> tasks, {
  bool? isAndroid,
}) async {
  if (!(isAndroid ?? Platform.isAndroid)) return;
  final tasksJson = jsonEncode(
    tasks
        .map(
          (t) => {
            'id': t.id,
            'title': t.title,
            'completed': t.completed,
            'source': t.source,
          },
        )
        .toList(),
  );
  await HomeWidget.saveWidgetData<String>(
    AppConstants.widgetDataKey,
    tasksJson,
  );
  await HomeWidget.updateWidget(name: AppConstants.widgetName);
}
