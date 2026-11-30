import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:widget_android_tasks/0_data/datasources/remote/task_remote_datasource.dart';
import 'package:widget_android_tasks/3_utils/app_constants.dart';
import 'package:widget_android_tasks/3_utils/errors/exceptions.dart';

const _apiKey = 'test-key';

void main() {
  setUp(() => dotenv.testLoad(fileInput: 'TASKS_API_KEY=$_apiKey'));

  test('envía la API key en el header x-api-key', () async {
    final sentHeaders = <String, String>{};
    final client = MockClient((request) async {
      sentHeaders.addAll(request.headers);
      return http.Response('[]', 200);
    });

    await TaskRemoteDataSourceImpl(client: client).getTasks();

    expect(sentHeaders[AppConstants.apiKeyHeader], _apiKey);
  });

  test('solo hace GET: la app no escribe en task-hub', () async {
    final methods = <String>[];
    final client = MockClient((request) async {
      methods.add(request.method);
      return http.Response('[]', 200);
    });

    await TaskRemoteDataSourceImpl(client: client).getTasks();

    expect(methods, ['GET']);
  });

  test('un 401 se reporta como ServerException', () async {
    final client = MockClient((_) async => http.Response('', 401));

    expect(
      TaskRemoteDataSourceImpl(client: client).getTasks(),
      throwsA(isA<ServerException>()),
    );
  });
}
