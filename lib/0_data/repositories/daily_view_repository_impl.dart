import 'package:logging/logging.dart';

import '../../1_domain/entities/case_entity.dart';
import '../../1_domain/entities/daily_snapshot.dart';
import '../../1_domain/entities/task_entity.dart';
import '../../1_domain/repositories/daily_view_repository.dart';
import '../../3_utils/config/view_config.dart';
import '../../3_utils/daily_view_constants.dart';
import '../../3_utils/errors/exceptions.dart';
import '../datasources/local/case_folders_datasource.dart';
import '../datasources/local/presente_datasource.dart';
import '../datasources/local/snapshot_store.dart';
import '../datasources/remote/task_remote_datasource.dart';
import '../models/case_model.dart';
import '../models/task_model.dart';

final _logger = Logger('DailyViewRepository');

/// Orígenes que task-hub junta. Si uno falla, la API responde igual y sin él.
const List<SourceId> _taskOrigins = [SourceId.todoist, SourceId.reminders];

typedef _Result<T> = ({T? data, SourceAlert? alert});

class DailyViewRepositoryImpl implements DailyViewRepository {
  final TaskRemoteDataSource remote;
  final CaseFoldersDataSource cases;
  final PresenteDataSource presente;
  final SnapshotStore store;
  final Future<ViewConfig> Function() loadConfig;
  final DateTime Function() clock;

  DailyViewRepositoryImpl({
    required this.remote,
    required this.cases,
    required this.presente,
    required this.store,
    required this.loadConfig,
    this.clock = DateTime.now,
  });

  @override
  Future<DailySnapshot> load() async {
    // Se relee en cada carga: el archivo es editable con la app abierta.
    final config = await _readConfig();
    final (tasks, caseList, lines) = await (
      _loadTasks(),
      _loadCases(config.data),
      _loadPresente(config.data),
    ).wait;

    return DailySnapshot(
      tasks: tasks.data,
      cases: caseList.data,
      presente: lines.data,
      rules: _rules(config.data),
      alerts: [
        if (config.alert != null) config.alert!,
        if (tasks.alert != null) tasks.alert!,
        ..._originAlerts(tasks),
        if (caseList.alert != null) caseList.alert!,
        if (lines.alert != null) lines.alert!,
      ],
    );
  }

  /// Sin configuración no se excluye nada.
  ListRules _rules(ViewConfig? config) => config == null
      ? const ListRules()
      : ListRules(
          hidden: config.hiddenLists,
          summarized: config.summarizedLists,
          employment: config.employmentLists,
          home: config.homeLists,
          undecided: config.undecidedLists,
          ideas: config.ideaLists,
        );

  Future<_Result<ViewConfig>> _readConfig() async {
    try {
      return (data: await loadConfig(), alert: null);
    } catch (error, stack) {
      _logger.warning('Configuración ilegible', error, stack);
      const problem = DailyViewStrings.configUnreadable;
      return (
        data: null,
        alert: SourceAlert(SourceId.config, '$problem: $error'),
      );
    }
  }

  Future<_Result<List<TaskEntity>>> _loadTasks() => _fetch(
        source: SourceId.taskHub,
        problem: DailyViewStrings.noResponse,
        read: () async {
          final models = await remote.getTasks();
          await _rememberOrigins(models);
          return models.map((m) => m.toEntity()).toList();
        },
        encode: (tasks) =>
            tasks.map((t) => TaskModel.fromEntity(t).toJson()).toList(),
        decode: (data) => (data as List<dynamic>)
            .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
            .map((m) => m.toEntity())
            .toList(),
      );

  Future<_Result<List<CaseEntity>>> _loadCases(ViewConfig? config) => _fetch(
        source: SourceId.cases,
        problem: DailyViewStrings.casesUnreadable,
        read: () => cases
            .read(dir: config!.casesDir, prefix: config.casesPrefix)
            .timeout(DailyViewConstants.localReadTimeout),
        encode: (items) => items.map(caseToJson).toList(),
        decode: (data) => (data as List<dynamic>)
            .map((e) => caseFromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Future<_Result<List<String>>> _loadPresente(ViewConfig? config) => _fetch(
        source: SourceId.presente,
        problem: DailyViewStrings.presenteUnreadable,
        read: () => presente
            .read(config!.presenteFile)
            .timeout(DailyViewConstants.localReadTimeout),
        encode: (lines) => lines,
        decode: (data) => (data as List<dynamic>).cast<String>().toList(),
      );

  /// Lee una fuente; si falla, entrega el último dato bueno y un aviso.
  /// Sin configuración, `read` falla y cae por el mismo camino.
  Future<_Result<T>> _fetch<T>({
    required SourceId source,
    required String problem,
    required Future<T> Function() read,
    required Object Function(T) encode,
    required T Function(Object) decode,
  }) async {
    try {
      final data = await read();
      await _remember(source.name, encode(data));
      return (data: data, alert: null);
    } catch (error, stack) {
      _logger.warning('Fuente sin respuesta: ${source.label}', error, stack);
      final last = store.read(source.name, decode);
      final detail =
          error is AppException ? '$problem (${error.message})' : problem;
      return (
        data: last?.data,
        alert: SourceAlert(source, detail, lastDataAt: last?.at),
      );
    }
  }

  /// Guardar la copia es secundario: si falla, el dato leído se muestra igual.
  Future<void> _remember(String key, Object data) async {
    try {
      await store.save(key, data, clock());
    } catch (error, stack) {
      _logger.warning('No se pudo guardar: $key', error, stack);
    }
  }

  Future<void> _rememberOrigins(List<TaskModel> models) async {
    for (final origin in _taskOrigins) {
      if (models.any((m) => m.source == origin.name)) {
        await _remember(origin.name, true);
      }
    }
  }

  List<SourceAlert> _originAlerts(_Result<List<TaskEntity>> tasks) {
    final data = tasks.data;
    // Con task-hub caído ya hay un aviso; no se repite por origen.
    if (tasks.alert != null || data == null) return const [];
    return [
      for (final origin in _taskOrigins)
        if (!data.any((t) => t.source == origin.name))
          SourceAlert(
            origin,
            DailyViewStrings.originEmpty,
            lastDataAt: store.read(origin.name, (value) => value)?.at,
          ),
    ];
  }
}
