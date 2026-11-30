import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widget_android_tasks/1_domain/entities/task_entity.dart';
import 'package:widget_android_tasks/2_application/background/android_home_widget.dart';

const _channel = MethodChannel('home_widget');
const _tasks = [
  TaskEntity(
    id: '1',
    title: 'Ejemplo',
    source: 'todoist',
    priority: 'none',
    completed: false,
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
      calls.add(call);
      return true;
    });
  });

  test('fuera de Android no llama al plugin', () async {
    await publishTasksToHomeWidget(_tasks, isAndroid: false);

    expect(calls, isEmpty);
  });

  test('en Android guarda los datos y refresca el widget', () async {
    await publishTasksToHomeWidget(_tasks, isAndroid: true);

    expect(calls.map((c) => c.method), ['saveWidgetData', 'updateWidget']);
    expect(
      (calls.first.arguments as Map)['data'],
      '[{"id":"1","title":"Ejemplo","completed":false,"source":"todoist"}]',
    );
  });
}
