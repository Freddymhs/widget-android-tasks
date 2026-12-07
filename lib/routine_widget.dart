/// Composición del ejecutable de la tarjeta «Ahora». Sin Flutter ni red: se
/// compila con `dart compile exe` (ver `bin/ahora_json.dart`).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:logging/logging.dart';

import '0_data/datasources/local/routine_datasource.dart';
import '1_domain/usecases/routine/build_routine_now.dart';
import '2_application/presenters/wheel_document.dart';
import '3_utils/config/view_config.dart';
import '3_utils/routine_constants.dart';

final _logger = Logger('routineWidget');

Future<Map<String, Object>> loadWheelDocument({
  required Map<String, String> env,
  DateTime Function() clock = DateTime.now,
}) async {
  try {
    final config = await loadViewConfig(env);
    final routineFile = config.routineFile;
    if (routineFile == null) return _empty({'hidden': true});
    return _fromRoutine(routineFile, config.modeFile, clock);
  } on Exception catch (error, stack) {
    return _unreadable(viewConfigPath(env), error, stack);
  }
}

Future<Map<String, Object>> _fromRoutine(
  String routineFile,
  String? modeFile,
  DateTime Function() clock,
) async {
  try {
    final items = await readRoutine(routineFile);
    final mode = await _readMode(modeFile);
    final now = clock();
    return buildWheelDocument(buildRoutineNow(items, now, mode: mode), now);
  } on Exception catch (error, stack) {
    return _unreadable(routineFile, error, stack);
  }
}

Map<String, Object> _unreadable(String path, Object error, StackTrace stack) {
  _logger.warning('No se pudo leer $path', error, stack);
  return _empty({'alert': '${RoutineStrings.unreadable} $path'});
}

Map<String, Object> _empty(Map<String, Object> content) => {
      'schema': RoutineConstants.schema,
      'refreshSeconds': RoutineConstants.maxRefresh.inSeconds,
      'title': RoutineStrings.title,
      ...content,
    };

/// Sin archivo de modo se muestra todo.
Future<String?> _readMode(String? path) async {
  if (path == null) return null;
  try {
    final json = jsonDecode(await File(path).readAsString());
    final mode = json is Map<String, dynamic> ? json['mode'] : null;
    return mode is String ? mode : null;
  } on Exception catch (error, stack) {
    _logger.warning('No se pudo leer $path', error, stack);
    return null;
  }
}
