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

DailyView _view(
  List<TaskEntity> tasks, {
  ListRules rules = const ListRules(),
  List<CaseEntity> cases = const [],
  DateTime? now,
}) =>
    buildDailyView(
      DailySnapshot(tasks: tasks, cases: cases, rules: rules),
      now ?? _now,
    );

List<String> _titles(Iterable<ListItem> items) =>
    items.map((i) => i.title).toList();

void main() {
  test('Con fecha: 7 días para el resto y la prioridad alta siempre', () {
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
    expect(view.dated.map((i) => i.overdue), [true, false, false, false]);
    expect(view.someday, isNull);
  });

  test('a igual día manda la prioridad, no la hora', () {
    final view = _view([
      _task('baja', due: DateTime(2030, 1, 11, 8), priority: 'low'),
      _task('ninguna', due: DateTime(2030, 1, 11)),
      _task('alta', due: DateTime(2030, 1, 11, 20), priority: 'high'),
      _task('media', due: DateTime(2030, 1, 11), priority: 'medium'),
    ]);

    expect(
      view.dated.map((i) => i.title),
      ['alta', 'media', 'baja', 'ninguna'],
    );
  });

  test('nada recurrente ni completado en ninguna parte', () {
    final view = _view(
      [
        _task('con fecha', due: _now, priority: 'high', recurring: true),
        _task('foco', priority: 'high', recurring: true),
        _task('en lista', list: 'Completa', recurring: true),
        _task('contada', list: 'Contada', recurring: true),
        _task('suelta', recurring: true),
        _task('hecha', completed: true),
      ],
      rules: const ListRules(full: ['Completa'], summarized: ['Contada']),
    );

    expect(view.dated, isEmpty);
    expect(view.focus, isEmpty);
    expect(view.lists.single.titles, isEmpty);
    expect(view.summaries, isEmpty);
    expect(view.someday, isNull);
  });

  test('Foco: alta sin fecha, tope 5; la sobrante sigue en su lugar', () {
    final view = _view([
      for (var i = 1; i <= 6; i++) _task('alta$i', priority: 'high'),
    ]);

    expect(
      _titles(view.focus!),
      ['alta1', 'alta2', 'alta3', 'alta4', 'alta5'],
    );
    expect(view.someday!.item.title, 'alta6');
    expect(view.someday!.total, 1);
  });

  test('listas completas: todos los títulos, sin idénticos ni lo de arriba',
      () {
    final view = _view(
      [
        _task('repetida', list: 'Uno'),
        _task('repetida ', list: 'Uno', section: 'S'),
        _task('en foco', list: 'Uno', priority: 'high'),
        _task('con fecha', list: 'Uno', due: _now),
        _task('lejana', list: 'Uno', due: DateTime(2030, 5)),
        _task('otra', list: 'Dos', section: 'T'),
      ],
      rules: const ListRules(full: ['Dos', 'Uno']),
    );

    expect(view.lists.map((l) => l.name), ['Dos', 'Uno']);
    expect(view.lists.first.titles, ['otra']);
    expect(view.lists.last.titles, ['repetida', 'lejana']);
    expect(view.someday, isNull);
  });

  test('lista resumida: solo conteo, ni en Foco ni en Para algún día', () {
    final view = _view(
      [
        _task('a', list: 'P', section: 'S', priority: 'high'),
        _task('b', list: 'P', section: 'S'),
        _task('c', list: 'P', section: 'S', due: _now),
      ],
      rules: const ListRules(summarized: ['P / S']),
    );

    expect(view.summaries.single.name, 'P / S');
    expect(view.summaries.single.count, 2);
    expect(view.focus, isEmpty);
    expect(view.dated.single.title, 'c');
    expect(view.someday, isNull);
  });

  test('un proyecto nuevo cae en Para algún día; lo excluido, en nada', () {
    final view = _view(
      [
        _task('nueva', list: 'Recién creado'),
        _task('por decidir', list: 'P', section: 'Triage'),
        _task('excluida', list: 'Fuera', priority: 'high', due: _now),
        _task('futura', list: 'Recién creado', due: DateTime(2030, 5)),
      ],
      rules: const ListRules(hidden: {'Fuera'}, undecided: {'P / Triage'}),
    );

    expect(view.someday!.item.title, 'nueva');
    expect(view.someday!.total, 1);
    expect(view.undecided!.item.title, 'por decidir');
    expect(view.dated, isEmpty);
    expect(view.focus, isEmpty);
    expect(view.hiddenCount, 1);
  });

  test('una a la vez: la hora elige, cambia cada 5 minutos y da la vuelta', () {
    final tasks = [_task('b'), _task('a'), _task('c')];
    final start = DateTime.utc(2030);
    Rotation at(int minutes) =>
        _view(tasks, now: start.add(Duration(minutes: minutes))).someday!;

    final first = at(0);
    expect(at(4).item.title, first.item.title);
    expect(
      {for (var i = 0; i < 3; i++) at(i * 5).item.title},
      {'a', 'b', 'c'},
    );
    expect(at(15).item.title, first.item.title);
    expect(first.total, 3);
    expect(first.item.title, ['a', 'b', 'c'][first.position - 1]);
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
    expect(view.dated.first.origin, 'Caso · pronto');
    expect(view.cases!.map((c) => c.name), ['lejos']);
    expect(view.casesWithoutStep, 1);
    expect(view.caseTotal, 3);
  });

  test('sin dato de una fuente queda null, no lista vacía', () {
    final view = buildDailyView(const DailySnapshot(), _now);

    expect(view.focus, isNull);
    expect(view.cases, isNull);
    expect(view.caseTotal, isNull);
    expect(view.presente, isNull);
  });
}
