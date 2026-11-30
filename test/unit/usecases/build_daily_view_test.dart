import 'package:flutter_test/flutter_test.dart';
import 'package:widget_android_tasks/1_domain/entities/case_entity.dart';
import 'package:widget_android_tasks/1_domain/entities/daily_snapshot.dart';
import 'package:widget_android_tasks/1_domain/entities/task_entity.dart';
import 'package:widget_android_tasks/1_domain/usecases/daily_view/build_daily_view.dart';

final _now = DateTime(2030, 1, 10, 18);

TaskEntity _task(
  String title, {
  DateTime? due,
  String priority = 'none',
  String source = 'todoist',
  String? list = 'Proyecto A',
  String? section,
  bool recurring = false,
  bool completed = false,
}) =>
    TaskEntity(
      id: title,
      title: title,
      source: source,
      priority: priority,
      list: list,
      section: section,
      dueDate: due,
      recurring: recurring,
      completed: completed,
    );

void main() {
  test('Con fecha: vencido, hoy y 7 días; el día 8 queda fuera', () {
    final view = buildDailyView(
      DailySnapshot(
        tasks: [
          _task('dia8', due: DateTime(2030, 1, 18)),
          _task('dia7', due: DateTime(2030, 1, 17, 23)),
          _task('vencida', due: DateTime(2030, 1, 9)),
          _task('hoy', due: DateTime(2030, 1, 10, 8)),
          _task('sin fecha'),
        ],
      ),
      _now,
    );

    expect(view.dated.map((i) => i.title), ['vencida', 'hoy', 'dia7']);
    expect(view.dated.map((i) => i.overdue), [true, false, false]);
  });

  test('a igual día manda la prioridad, no la hora', () {
    final view = buildDailyView(
      DailySnapshot(
        tasks: [
          _task('baja', due: DateTime(2030, 1, 11, 8), priority: 'low'),
          _task('ninguna', due: DateTime(2030, 1, 11)),
          _task('alta', due: DateTime(2030, 1, 11, 20), priority: 'high'),
          _task('media', due: DateTime(2030, 1, 11), priority: 'medium'),
        ],
      ),
      _now,
    );

    expect(
      view.dated.map((i) => i.title),
      ['alta', 'media', 'baja', 'ninguna'],
    );
  });

  test('recurrentes y completadas no entran en Con fecha', () {
    final view = buildDailyView(
      DailySnapshot(
        tasks: [
          _task('recurrente', due: _now, recurring: true),
          _task('hecha', due: _now, completed: true),
        ],
      ),
      _now,
    );

    expect(view.dated, isEmpty);
    expect(view.lists!.single.tasks.map((t) => t.title), ['recurrente']);
  });

  test('casos y tareas se mezclan por fecha', () {
    final view = buildDailyView(
      DailySnapshot(
        tasks: [_task('tarea', due: DateTime(2030, 1, 12))],
        cases: [
          CaseEntity(
            name: 'caso',
            nextStep: 'paso',
            nextStepDate: DateTime(2030, 1, 11),
          ),
        ],
      ),
      _now,
    );

    expect(view.dated.map((i) => i.title), ['paso', 'tarea']);
    expect(view.dated.first.origin, 'Caso · caso');
  });

  test('casos ordenados por fecha; sin próximo paso al final', () {
    final cases = [
      const CaseEntity(name: 'a'),
      CaseEntity(name: 'b', nextStep: 'x', nextStepDate: DateTime(2031)),
      CaseEntity(name: 'c', nextStep: 'y', nextStepDate: DateTime(2030)),
    ];

    final view = buildDailyView(DailySnapshot(cases: cases), _now);

    expect(view.cases!.map((c) => c.name), ['c', 'b', 'a']);
  });

  test('listas agrupadas por origen, proyecto y sección', () {
    final view = buildDailyView(
      DailySnapshot(
        tasks: [
          _task('1', section: 'S'),
          _task('2'),
          _task('3', source: 'reminders', list: 'Lista R'),
          _task('4', list: null),
        ],
      ),
      _now,
    );

    expect(view.lists!.map((g) => g.label), [
      'Reminders · Lista R',
      'Todoist · Proyecto A',
      'Todoist · Proyecto A / S',
      'Todoist · Sin lista',
    ]);
  });

  test('ocultar un proyecto oculta sus secciones, también en Con fecha', () {
    final view = buildDailyView(
      DailySnapshot(
        tasks: [
          _task('1', due: _now),
          _task('2', section: 'S'),
          _task('3', list: 'Otro', section: 'T'),
          _task('4', list: 'Otro'),
        ],
        hiddenLists: const {'Proyecto A', 'Otro / T'},
      ),
      _now,
    );

    expect(view.dated, isEmpty);
    expect(view.lists!.map((g) => g.label), ['Todoist · Otro']);
    expect(view.hiddenCount, 3);
  });

  test('sin dato de una fuente queda null, no lista vacía', () {
    final view = buildDailyView(const DailySnapshot(), _now);

    expect(view.lists, isNull);
    expect(view.cases, isNull);
    expect(view.presente, isNull);
  });
}
