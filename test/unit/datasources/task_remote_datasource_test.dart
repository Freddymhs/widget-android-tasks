import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:widget_android_tasks/0_data/datasources/remote/task_remote_datasource.dart';
import 'package:widget_android_tasks/3_utils/app_constants.dart';
import 'package:widget_android_tasks/3_utils/errors/exceptions.dart';

const _apiKey = 'test-key';

TaskRemoteDataSourceImpl _dataSource(http.Client client) =>
    TaskRemoteDataSourceImpl(client: client, apiKey: () => _apiKey);

void main() {
  test('envía la API key en el header x-api-key', () async {
    final sentHeaders = <String, String>{};
    final client = MockClient((request) async {
      sentHeaders.addAll(request.headers);
      return http.Response('[]', 200);
    });

    await _dataSource(client).getTasks();

    expect(sentHeaders[AppConstants.apiKeyHeader], _apiKey);
  });

  test('solo hace GET: la app no escribe en task-hub', () async {
    final methods = <String>[];
    final client = MockClient((request) async {
      methods.add(request.method);
      return http.Response('[]', 200);
    });

    await _dataSource(client).getTasks();

    expect(methods, ['GET']);
  });

  test('lee UTF-8 aunque la respuesta no declare charset', () async {
    final body = utf8.encode(
      '[{"id":"1","title":"título","source":"todoist",'
      '"priority":"none","completed":false}]',
    );
    final client = MockClient((_) async => http.Response.bytes(body, 200));

    final tasks = await _dataSource(client).getTasks();

    expect(tasks.single.title, 'título');
  });

  test('un 401 se reporta como ServerException', () async {
    final client = MockClient((_) async => http.Response('', 401));

    expect(
      _dataSource(client).getTasks(),
      throwsA(isA<ServerException>()),
    );
  });
}
