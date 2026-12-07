import 'package:flutter_test/flutter_test.dart';
import 'package:widget_android_tasks/1_domain/entities/case_entity.dart';
import 'package:widget_android_tasks/1_domain/entities/daily_snapshot.dart';
import 'package:widget_android_tasks/1_domain/entities/task_entity.dart';
import 'package:widget_android_tasks/1_domain/usecases/daily_view/build_daily_view.dart';

final _now = DateTime(2030, 1, 10, 18);

const _rules = ListRules(
  hidden: {'Fuera'},
  summarized: ['P / Contada'],
  employment: {'P / Empleo'},
  home: ['Casa'],
  undecided: {'P / Triage'},
  ideas: ['Dos', 'Uno'],
);

TaskEntity _task(
  String title, {
  DateTime? due,
  String priority = 'none',
  String? list = 'Otra',
  String? section,
  bool recurring = false,
  bool completed = false,
}) =>
    TaskEntity(
      id: title,
      title: title,
      source: 'todoist',
      priority: priority,
      list: list,
      section: section,
      dueDate: due,
      recurring: recurring,
      completed: completed,
    );

DailyView _view(
  List<TaskEntity> tasks, {
  List<CaseEntity> cases = const [],
}) =>
    buildDailyView(
      DailySnapshot(tasks: tasks, cases: cases, rules: _rules),
      _now,
    );

void main() {
  test('con fecha: 7 días para el resto y la prioridad alta siempre', () {
    final view = _view([
      _task('dia8', due: DateTime(2030, 1, 18)),
      _task('lejana alta', due: DateTime(2030, 3, 1), priority: 'high'),
      _task('dia7', due: DateTime(2030, 1, 17, 23)),
      _task('vencida', due: DateTime(2030, 1, 9)),
      _task('hoy', due: DateTime(2030, 1, 10, 8)),
    ]);

    expect(
      view.dated.map((i) => i.title),
      ['vencida', 'hoy', 'dia7', 'lejana alta'],
    );
    expect(view.dated.map((i) => i.daysLeft), [-1, 0, 7, 50]);
    // La que aún no entra queda guardada, no se pierde.
    expect(view.later, 1);
  });

  test('a igual día manda la prioridad, no la hora', () {
    final view = _view([
      _task('baja', due: DateTime(2030, 1, 11, 8), priority: 'low'),
      _task('alta', due: DateTime(2030, 1, 11, 20), priority: 'high'),
      _task('media', due: DateTime(2030, 1, 11), priority: 'medium'),
    ]);

    expect(view.dated.map((i) => i.title), ['alta', 'media', 'baja']);
  });

  test('alta sin fecha: la de empleo aparte; el resto va a hoy', () {
    final view = _view([
      for (var i = 1; i <= 6; i++)
        _task('empleo$i', list: 'P', section: 'Empleo', priority: 'high'),
      _task('de casa', list: 'Casa', priority: 'high'),
      _task('de triage', list: 'P', section: 'Triage', priority: 'high'),
    ]);

    expect(view.urgent, ['de casa', 'de triage']);
    expect(view.employment, hasLength(6));
    expect(view.home, isEmpty);
    expect(view.undecided, isEmpty);
  });

  test('casa, por decidir e ideas muestran sus títulos', () {
    final view = _view([
      _task('repetida', list: 'Casa'),
      _task('repetida ', list: 'Casa', section: 'S'),
      _task('lejana de casa', list: 'Casa', due: DateTime(2030, 5)),
      _task('a', list: 'P', section: 'Triage'),
      _task('b', list: 'P', section: 'Triage'),
      _task('de uno', list: 'Uno'),
      _task('de dos', list: 'Dos', section: 'T'),
      _task('idea lejana', list: 'Uno', due: DateTime(2030, 5)),
    ]);

    expect(view.home, ['repetida', 'lejana de casa']);
    expect(view.undecided, ['a', 'b']);
    expect(view.ideas, ['de dos', 'de uno']);
    expect(view.later, 1);
  });

  test('lo nuevo se guarda y lo excluido no existe', () {
    final view = _view([
      _task('nueva', list: 'Recién creado'),
      _task('empleo sin urgencia', list: 'P', section: 'Empleo'),
      _task('excluida', list: 'Fuera', priority: 'high', due: _now),
    ]);

    expect(view.later, 2);
    expect(view.dated, isEmpty);
    expect(view.urgent, isEmpty);
  });

  test('lista resumida: solo conteo, salvo lo que tiene fecha', () {
    final view = _view([
      _task('a', list: 'P', section: 'Contada', priority: 'high'),
      _task('b', list: 'P', section: 'Contada'),
      _task('c', list: 'P', section: 'Contada', due: _now),
    ]);

    expect(view.summaries.single.name, 'P / Contada');
    expect(view.summaries.single.count, 2);
    expect(view.urgent, isEmpty);
    expect(view.dated.single.title, 'c');
    expect(view.later, 0);
  });

  test('nada recurrente ni completado en ninguna parte', () {
    final view = _view([
      _task('con fecha', due: _now, priority: 'high', recurring: true),
      _task('urgente', priority: 'high', recurring: true),
      _task('en casa', list: 'Casa', recurring: true),
      _task('guardada', recurring: true),
      _task('hecha', completed: true),
    ]);

    expect(view.dated, isEmpty);
    expect(view.urgent, isEmpty);
    expect(view.home, isEmpty);
    expect(view.later, 0);
  });

  test('casos y tareas se mezclan; el caso mostrado no se repite', () {
    final view = _view(
      [_task('tarea', due: DateTime(2030, 1, 12))],
      cases: [
        CaseEntity(
          name: 'pronto',
          nextStep: 'paso',
          nextStepDate: DateTime(2030, 1, 11),
        ),
        CaseEntity(
          name: 'lejos',
          nextStep: 'x',
          nextStepDate: DateTime(2031),
        ),
        const CaseEntity(name: 'sin paso'),
      ],
    );

    expect(view.dated.map((i) => i.title), ['paso', 'tarea']);
    expect(view.dated.first.caseName, 'pronto');
    expect(view.cases!.map((c) => c.name), ['lejos']);
    expect(view.casesWithoutStep, 1);
    expect(view.caseTotal, 3);
  });

  test('sin dato de una fuente se sabe, no es una lista vacía', () {
    final view = buildDailyView(const DailySnapshot(), _now);

    expect(view.hasTasks, isFalse);
    expect(view.cases, isNull);
    expect(view.caseTotal, isNull);
    expect(view.presente, isNull);
  });
}
