/// Composición del ejecutable que alimenta al widget de GNOME. Sin Flutter:
/// se compila con `dart compile exe` (ver `bin/vista_json.dart`).
library;

import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';

import '0_data/datasources/local/case_folders_datasource.dart';
import '0_data/datasources/local/file_store.dart';
import '0_data/datasources/local/presente_datasource.dart';
import '0_data/datasources/local/snapshot_store.dart';
import '0_data/datasources/remote/task_remote_datasource.dart';
import '0_data/repositories/daily_view_repository_impl.dart';
import '1_domain/usecases/daily_view/build_daily_view.dart';
import '2_application/presenters/desktop_widget_document.dart';
import '3_utils/config/env_file.dart';
import '3_utils/config/view_config.dart';
import '3_utils/daily_view_constants.dart';
import '3_utils/desktop_widget_constants.dart';

final _logger = Logger('desktopWidget');

Future<Map<String, Object>> loadDesktopWidgetDocument({
  required Map<String, String> env,
  http.Client? client,
  DateTime Function() clock = DateTime.now,
}) async {
  final secrets = await _readEnvFile(env);
  final url = secrets[DesktopWidgetConstants.apiUrlVar];
  final repository = DailyViewRepositoryImpl(
    remote: TaskRemoteDataSourceImpl(
      apiKey: () => secrets[DesktopWidgetConstants.apiKeyVar] ?? '',
      endpoint: url == null || url.isEmpty ? null : Uri.parse(url),
      client: client,
    ),
    cases: CaseFoldersDataSource(),
    presente: PresenteDataSource(),
    store: SnapshotStore(FileStore(_cacheDirectory(env))),
    loadConfig: () => loadViewConfig(env),
    clock: clock,
  );
  final snapshot = await repository.load();
  final now = clock();
  return buildDesktopWidgetDocument(buildDailyView(snapshot, now), now);
}

/// Sin archivo no hay clave y task-hub responde 401: la vista lo muestra.
Future<Map<String, String>> _readEnvFile(Map<String, String> env) async {
  final directory = File(viewConfigPath(env)).parent.path;
  final file = File('$directory/${DesktopWidgetConstants.envFileName}');
  try {
    return parseEnvFile(await file.readAsString());
  } on FileSystemException catch (error, stack) {
    _logger.warning('No se pudo leer ${file.path}', error, stack);
    return const {};
  }
}

String _cacheDirectory(Map<String, String> env) {
  final base = envValue(env, DesktopWidgetConstants.cacheHomeVar) ??
      '${env[DailyViewConstants.homeEnvVar]}/.cache';
  return '$base/${DesktopWidgetConstants.cacheDirName}';
}
