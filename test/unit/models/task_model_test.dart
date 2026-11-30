import 'package:flutter_test/flutter_test.dart';
import 'package:widget_android_tasks/0_data/models/task_model.dart';

const Map<String, dynamic> _required = {
  'id': 'tdo-1',
  'title': 'Tarea de ejemplo',
  'source': 'todoist',
  'priority': 'high',
  'completed': false,
};

void main() {
  test('lee dueDate, section, list y recurring', () {
    final entity = TaskModel.fromJson({
      ..._required,
      'dueDate': '2030-01-15',
      'section': 'Seccion A',
      'list': 'Proyecto A',
      'recurring': true,
    }).toEntity();

    expect(entity.dueDate, DateTime(2030, 1, 15));
    expect(entity.section, 'Seccion A');
    expect(entity.list, 'Proyecto A');
    expect(entity.recurring, isTrue);
  });

  test('los opcionales pueden faltar, incluida list', () {
    final entity = TaskModel.fromJson(_required).toEntity();

    expect(entity.dueDate, isNull);
    expect(entity.section, isNull);
    expect(entity.list, isNull);
    expect(entity.recurring, isFalse);
  });

  test('una fecha con Z se pasa a hora local', () {
    final entity = TaskModel.fromJson(
      {..._required, 'dueDate': '2030-01-15T12:00:00Z'},
    ).toEntity();

    expect(entity.dueDate!.isUtc, isFalse);
    expect(entity.dueDate, DateTime.utc(2030, 1, 15, 12).toLocal());
  });

  test('toJson conserva todos los campos', () {
    final model = TaskModel.fromJson({
      ..._required,
      'dueDate': '2030-01-15T09:30:00',
      'section': 'Seccion A',
      'list': 'Proyecto A',
      'recurring': true,
    });

    expect(
      TaskModel.fromJson(model.toJson()).toEntity(),
      model.toEntity(),
    );
  });
}
