import 'package:flutter_test/flutter_test.dart';
import 'package:widget_android_tasks/1_domain/entities/case_entity.dart';
import 'package:widget_android_tasks/1_domain/entities/daily_snapshot.dart';
import 'package:widget_android_tasks/1_domain/entities/task_entity.dart';
import 'package:widget_android_tasks/1_domain/usecases/daily_view/build_daily_view.dart';
import 'package:widget_android_tasks/2_application/presenters/daily_view_presenter.dart';
import 'package:widget_android_tasks/2_application/presenters/desktop_widget_document.dart';
import 'package:widget_android_tasks/3_utils/daily_view_constants.dart';
import 'package:widget_android_tasks/3_utils/desktop_widget_constants.dart';

final _now = DateTime(2030, 1, 10, 9, 5);

const _rules = ListRules(
  summarized: ['Contada'],
  employment: {'P / Empleo'},
  home: ['Casa'],
  undecided: {'P / Triage'},
  ideas: ['Ideas'],
);

TaskEntity _task(
  String title, {
  DateTime? due,
  String list = 'Lista',
  String? section,
  String priority = 'none',
}) =>
    TaskEntity(
      id: title,
      title: title,
      source: 'todoist',
      priority: priority,
      completed: false,
      list: list,
      section: section,
      dueDate: due,
    );

Map<String, Object> _document(DailySnapshot snapshot) =>
    buildDesktopWidgetDocument(buildDailyView(snapshot, _now), _now);

List<Map<String, Object>> _blocks(DailySnapshot snapshot) =>
    _document(snapshot)['blocks']! as List<Map<String, Object>>;

List<Object?> _headings(DailySnapshot snapshot) => _blocks(snapshot)
    .where((b) => b['kind'] == BlockKind.heading)
    .map((b) => b['text'])
    .toList();

/// Bloques entre el título pedido y el siguiente, sin el pie.
List<Map<String, Object>> _section(DailySnapshot snapshot, String title) {
  final blocks = _blocks(snapshot);
  final start = blocks.indexWhere(
    (b) => b['kind'] == BlockKind.heading && b['text'] == title,
  );
  return blocks
      .skip(start + 1)
      .takeWhile(
        (b) => b['kind'] != BlockKind.heading && b['startsFooter'] != true,
      )
      .toList();
}

List<Object?> _footer(DailySnapshot snapshot) => _blocks(snapshot)
    .skipWhile((b) => b['startsFooter'] != true)
    .map((b) => b['text'])
    .toList();

const _empty = DailySnapshot(tasks: [], cases: [], presente: []);

final _full = DailySnapshot(
  presente: const ['recordar esto'],
  rules: _rules,
  tasks: [
    _task('lejana alta', due: DateTime(2030, 1, 20), priority: 'high'),
    _task('atrasada', due: DateTime(2030, 1, 8)),
    _task('urgente', priority: 'high'),
    _task('postular', list: 'P', section: 'Empleo', priority: 'high'),
    _task('pan', list: 'Casa'),
    _task('Tengo que revisar algo', list: 'P', section: 'Triage'),
    _task('un invento', list: 'Ideas'),
    _task('salud', list: 'Contada'),
    _task('suelta'),
  ],
  cases: [
    CaseEntity(
      name: 'uno',
      nextStep: 'llamar',
      nextStepDate: DateTime(2030, 3),
    ),
    const CaseEntity(name: 'dos'),
  ],
);

void main() {
  test('grupos en orden: hoy a lo ancho, tres columnas y el pie', () {
    final document = _document(_full);

    expect(document['schema'], DesktopWidgetConstants.schema);
    expect(document['title'], DailyViewStrings.title);
    expect(document['updated'], 'Actualizado 09:05');
    expect(_headings(_full), [
      'HOY',
      'EMPLEO',
      'CASA Y COMPRAS',
      'POR DECIDIR (1)',
      'IDEAS',
      'DESPUÉS: 1 guardada',
    ]);
    expect(
      _blocks(_full).where((b) => b['newColumn'] == true).map((b) => b['text']),
      ['EMPLEO', 'POR DECIDIR (1)', 'IDEAS'],
    );
    expect(_footer(_full), [
      'Presente: recordar esto',
      'uno: llamar · 01/03',
      '1 sin próximo paso',
      'Contada: 1',
    ]);
  });

  test('hoy: grande, hasta dos líneas, con cuenta regresiva y sin ruta', () {
    expect(_section(_full, 'HOY'), [
      {
        'kind': BlockKind.row,
        'text': 'atrasada',
        'side': 'vencido 08/01',
        'overdue': true,
        'large': true,
        'lines': 2,
      },
      {
        'kind': BlockKind.row,
        'text': 'lejana alta',
        'side': 'en 10 días · 20/01',
        'large': true,
        'lines': 2,
      },
      {'kind': BlockKind.row, 'text': 'urgente', 'large': true, 'lines': 2},
    ]);
  });

  test('hoy y en 1 día; un caso lleva su nombre delante', () {
    final snapshot = DailySnapshot(
      tasks: [_task('a', due: _now)],
      cases: [
        CaseEntity(
          name: 'tema',
          nextStep: 'ir',
          nextStepDate: DateTime(2030, 1, 11),
        ),
      ],
    );

    final rows = _section(snapshot, 'HOY');

    expect(rows.map((b) => b['side']), ['hoy', 'en 1 día · 11/01']);
    expect(rows.last['text'], 'tema: ir');
  });

  test('los demás grupos: una línea por ítem y sin ruta', () {
    expect(_section(_full, 'EMPLEO'), [
      {'kind': BlockKind.row, 'text': 'postular', 'lines': 1},
    ]);
    expect(_section(_full, 'CASA Y COMPRAS').single['text'], 'pan');
    expect(_section(_full, 'POR DECIDIR (1)').single['text'], 'Revisar algo');
    expect(_section(_full, 'IDEAS').single['text'], 'un invento');
    expect(_blocks(_full).where((b) => b.containsKey('detail')), isEmpty);
  });

  test('quita arranques de relleno sin dejar la línea vacía', () {
    expect(withoutFiller('tegngo qe seguir con esto'), 'Seguir con esto');
    expect(withoutFiller('Tengo queaveriguar algo'), 'Averiguar algo');
    expect(withoutFiller('Me falta un comando'), 'Un comando');
    expect(withoutFiller('Creo que tengo que ordenar'), 'Ordenar');
    expect(withoutFiller('Tengo quesos'), 'Tengo quesos');
    expect(withoutFiller('Necesito '), 'Necesito ');
    expect(withoutFiller('RAG con ejemplos'), 'RAG con ejemplos');
  });

  test('sin nada: solo hoy, y lo dice', () {
    expect(_headings(_empty), ['HOY']);
    expect(
      _section(_empty, 'HOY').single['text'],
      DailyViewStrings.noToday,
    );
    expect(_footer(_empty), [DailyViewStrings.noPresente]);
  });

  test('fuente caída: aviso arriba y nunca dice que no hay', () {
    final snapshot = DailySnapshot(
      cases: const [],
      presente: const [],
      alerts: [
        SourceAlert(
          SourceId.taskHub,
          'no responde',
          lastDataAt: DateTime(2030, 1, 9, 22, 30),
        ),
      ],
    );

    expect(_blocks(snapshot).first, {
      'kind': BlockKind.alert,
      'text': 'task-hub: no responde. Último dato: 09/01 22:30',
    });
    expect(_section(snapshot, 'HOY'), [
      {'kind': BlockKind.note, 'text': DailyViewStrings.noData},
    ]);
  });

  test('con avisos pide reintentar antes', () {
    const failing = DailySnapshot(
      alerts: [SourceAlert(SourceId.taskHub, 'no responde')],
    );

    expect(
      _document(_empty)['refreshSeconds'],
      DailyViewConstants.refreshInterval.inSeconds,
    );
    expect(
      _document(failing)['refreshSeconds'],
      DesktopWidgetConstants.retryInterval.inSeconds,
    );
  });
}
