import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:widget_android_tasks/3_utils/app_constants.dart';
import 'package:widget_android_tasks/desktop_widget.dart';

const Map<String, Object> _task = {
  'id': '1',
  'title': 'Tarea de prueba',
  'source': 'todoist',
  'priority': 'none',
  'completed': false,
  'list': 'Lista',
};

void main() {
  late Directory root;
  late Map<String, String> env;
  late List<http.Request> requests;
  late bool apiDown;

  final client = MockClient((request) async {
    requests.add(request);
    if (apiDown) throw const SocketException('sin red');
    return http.Response(jsonEncode([_task]), 200);
  });

  setUp(() {
    root = Directory.systemTemp.createTempSync('vista_widget_');
    env = {
      'HOME': root.path,
      'XDG_CONFIG_HOME': '${root.path}/config',
      'XDG_CACHE_HOME': '${root.path}/cache',
    };
    requests = [];
    apiDown = false;
    final config = Directory('${root.path}/config/widget-android-tasks')
      ..createSync(recursive: true);
    Directory('${root.path}/casos').createSync();
    File('${root.path}/presente.md').writeAsStringSync('- linea\n');
    File('${config.path}/vista.json').writeAsStringSync(
      jsonEncode({
        'casosDir': '~/casos',
        'presenteArchivo': '~/presente.md',
      }),
    );
    File('${config.path}/task-hub.env')
        .writeAsStringSync('TASKS_API_KEY=clave-falsa\n');
  });

  tearDown(() => root.deleteSync(recursive: true));

  Future<String> load(DateTime now) async => jsonEncode(
        await loadDesktopWidgetDocument(
          env: env,
          client: client,
          clock: () => now,
        ),
      );

  test('usa la clave y la URL por defecto, solo con GET', () async {
    final output = await load(DateTime(2030, 1, 10, 9));

    final request = requests.single;
    expect(request.method, 'GET');
    expect(request.url, Uri.parse(AppConstants.tasksEndpoint));
    expect(request.headers[AppConstants.apiKeyHeader], 'clave-falsa');
    expect(output, contains('linea'));
    expect(output, isNot(contains('clave-falsa')));
  });

  test('TASKS_API_URL del archivo manda', () async {
    File('${root.path}/config/widget-android-tasks/task-hub.env')
        .writeAsStringSync('TASKS_API_URL=http://localhost:1/x\n');

    await load(DateTime(2030, 1, 10, 9));

    expect(requests.single.url.toString(), 'http://localhost:1/x');
  });

  test('task-hub caído: muestra el último dato con su hora', () async {
    await load(DateTime(2030, 1, 10, 9));
    apiDown = true;

    final output = await load(DateTime(2030, 1, 10, 11));

    expect(output, contains('DESPUÉS: 1 guardada'));
    expect(output, contains('task-hub: no responde'));
    expect(output, contains('Último dato: 09:00'));
  });

  test('sin configuración ni clave: avisa y no revienta', () async {
    Directory('${root.path}/config').deleteSync(recursive: true);

    final output = await load(DateTime(2030, 1, 10, 9));

    expect(output, contains('Configuración: no se pudo leer'));
    expect(requests.single.headers[AppConstants.apiKeyHeader], isEmpty);
  });
}
