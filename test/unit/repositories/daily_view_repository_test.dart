import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:widget_android_tasks/0_data/datasources/local/case_folders_datasource.dart';
import 'package:widget_android_tasks/0_data/datasources/local/preferences_store.dart';
import 'package:widget_android_tasks/0_data/datasources/local/presente_datasource.dart';
import 'package:widget_android_tasks/0_data/datasources/local/snapshot_store.dart';
import 'package:widget_android_tasks/0_data/datasources/remote/task_remote_datasource.dart';
import 'package:widget_android_tasks/0_data/models/task_model.dart';
import 'package:widget_android_tasks/0_data/repositories/daily_view_repository_impl.dart';
import 'package:widget_android_tasks/1_domain/entities/daily_snapshot.dart';
import 'package:widget_android_tasks/3_utils/config/view_config.dart';
import 'package:widget_android_tasks/3_utils/errors/exceptions.dart';

class _FakeRemote implements TaskRemoteDataSource {
  List<TaskModel> tasks = [_model('todoist'), _model('reminders')];
  bool down = false;

  @override
  Future<List<TaskModel>> getTasks() async {
    if (down) throw NetworkException(message: 'sin red');
    return tasks;
  }
}

class _ReadOnlyStore extends SnapshotStore {
  _ReadOnlyStore(super.store);

  @override
  Future<void> save(String key, Object data, DateTime at) async =>
      throw const FileSystemException('disco lleno');
}

TaskModel _model(String source) => TaskModel(
      id: source,
      title: 'Tarea $source',
      source: source,
      priority: 'none',
      completed: false,
    );

void main() {
  late Directory root;
  late _FakeRemote remote;
  late DateTime now;
  late bool configBroken;
  late bool storeBroken;

  setUp(() {
    root = Directory.systemTemp.createTempSync('vista_repo_');
    Directory('${root.path}/caso-a').createSync();
    File('${root.path}/caso-a/LEEME.md').writeAsStringSync('# A');
    File('${root.path}/presente.md').writeAsStringSync('- linea\n');
    SharedPreferences.setMockInitialValues({});
    remote = _FakeRemote();
    now = DateTime(2030, 1, 10, 9);
    configBroken = false;
    storeBroken = false;
  });

  tearDown(() => root.deleteSync(recursive: true));

  Future<PreferencesStore> preferencesStore() async =>
      PreferencesStore(await SharedPreferences.getInstance());

  Future<DailyViewRepositoryImpl> repository() async => DailyViewRepositoryImpl(
        remote: remote,
        cases: CaseFoldersDataSource(),
        presente: PresenteDataSource(),
        store: storeBroken
            ? _ReadOnlyStore(await preferencesStore())
            : SnapshotStore(await preferencesStore()),
        clock: () => now,
        loadConfig: () async {
          if (configBroken) throw const FormatException('rota');
          return ViewConfig(
            casesDir: root.path,
            casesPrefix: 'caso-',
            presenteFile: '${root.path}/presente.md',
            hiddenLists: const {'Oculta'},
            employmentLists: const {'Empleo'},
            homeLists: const ['Casa'],
            ideaLists: const ['Ideas'],
            summarizedLists: const ['Contada'],
            undecidedLists: const {'Triage'},
          );
        },
      );

  SourceAlert alertFor(DailySnapshot snapshot, SourceId source) =>
      snapshot.alerts.singleWhere((a) => a.source == source);

  test('todo responde: datos y ningún aviso', () async {
    final snapshot = await (await repository()).load();

    expect(snapshot.alerts, isEmpty);
    expect(snapshot.tasks, hasLength(2));
    expect(snapshot.cases!.single.name, 'a');
    expect(snapshot.presente, ['linea']);
    expect(
      snapshot.rules,
      const ListRules(
        hidden: {'Oculta'},
        employment: {'Empleo'},
        home: ['Casa'],
        ideas: ['Ideas'],
        summarized: ['Contada'],
        undecided: {'Triage'},
      ),
    );
  });

  test('si no puede guardar la copia, igual muestra lo leído', () async {
    storeBroken = true;

    final snapshot = await (await repository()).load();

    expect(snapshot.tasks, hasLength(2));
    expect(snapshot.presente, ['linea']);
    expect(snapshot.alerts, isEmpty);
  });

  test('API apagada: conserva el último dato y su hora, y avisa', () async {
    await (await repository()).load();
    remote.down = true;
    final firstLoad = now;
    now = now.add(const Duration(hours: 2));

    // Repositorio nuevo: el último dato sobrevive a reiniciar la app.
    final snapshot = await (await repository()).load();

    expect(snapshot.tasks, hasLength(2));
    expect(alertFor(snapshot, SourceId.taskHub).lastDataAt, firstLoad);
    expect(snapshot.alerts, hasLength(1));
  });

  test('API apagada sin dato previo: tasks null, no vacío', () async {
    remote.down = true;

    final snapshot = await (await repository()).load();

    expect(snapshot.tasks, isNull);
    expect(alertFor(snapshot, SourceId.taskHub).lastDataAt, isNull);
  });

  test('task-hub sin tareas de un origen: avisa con la última hora', () async {
    await (await repository()).load();
    final firstLoad = now;
    now = now.add(const Duration(hours: 1));
    remote.tasks = [_model('todoist')];

    final snapshot = await (await repository()).load();

    expect(snapshot.tasks, hasLength(1));
    expect(alertFor(snapshot, SourceId.reminders).lastDataAt, firstLoad);
    expect(snapshot.alerts, hasLength(1));
  });

  test('archivo de presente ausente: último dato y aviso', () async {
    await (await repository()).load();
    File('${root.path}/presente.md').deleteSync();

    final snapshot = await (await repository()).load();

    expect(snapshot.presente, ['linea']);
    expect(alertFor(snapshot, SourceId.presente).lastDataAt, now);
  });

  test('carpeta de casos ausente sin dato previo: null y aviso', () async {
    root.deleteSync(recursive: true);

    final snapshot = await (await repository()).load();
    root.createSync();

    expect(snapshot.cases, isNull);
    expect(snapshot.presente, isNull);
    expect(alertFor(snapshot, SourceId.cases).lastDataAt, isNull);
  });

  test('configuración rota: las tareas se ven y casos/presente avisan',
      () async {
    configBroken = true;

    final snapshot = await (await repository()).load();

    expect(snapshot.tasks, hasLength(2));
    expect(snapshot.cases, isNull);
    expect(
      snapshot.alerts.map((a) => a.source),
      [SourceId.config, SourceId.cases, SourceId.presente],
    );
  });
}
