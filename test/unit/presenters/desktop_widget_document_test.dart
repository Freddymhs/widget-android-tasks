import 'package:flutter_test/flutter_test.dart';
import 'package:widget_android_tasks/1_domain/entities/case_entity.dart';
import 'package:widget_android_tasks/1_domain/entities/daily_snapshot.dart';
import 'package:widget_android_tasks/1_domain/entities/task_entity.dart';
import 'package:widget_android_tasks/1_domain/usecases/daily_view/build_daily_view.dart';
import 'package:widget_android_tasks/2_application/presenters/desktop_widget_document.dart';
import 'package:widget_android_tasks/3_utils/daily_view_constants.dart';
import 'package:widget_android_tasks/3_utils/desktop_widget_constants.dart';

final _now = DateTime(2030, 1, 10, 9, 5);

const _rules = ListRules(
  full: ['Completa'],
  summarized: ['Contada'],
  undecided: {'P / Triage'},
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

/// Bloques entre el título pedido y el siguiente.
List<Map<String, Object>> _section(DailySnapshot snapshot, String title) {
  final blocks = _blocks(snapshot);
  final start = blocks.indexWhere(
    (b) => b['kind'] == BlockKind.heading && b['text'] == title,
  );
  return blocks
      .skip(start + 1)
      .takeWhile((b) => b['kind'] != BlockKind.heading)
      .toList();
}

const _empty = DailySnapshot(tasks: [], cases: [], presente: []);

final _full = DailySnapshot(
  presente: const ['recordar esto'],
  rules: _rules,
  tasks: [
    _task('lejana alta', due: DateTime(2030, 1, 20), priority: 'high'),
    _task('atrasada', due: DateTime(2030, 1, 8)),
    _task('urgente', priority: 'high'),
    _task('titulo', list: 'Completa'),
    _task('salud', list: 'Contada'),
    _task('idea', list: 'P', section: 'Triage'),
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
  test('cabecera y partes en orden, con las tres columnas marcadas', () {
    final document = _document(_full);

    expect(document['schema'], DesktopWidgetConstants.schema);
    expect(document['title'], DailyViewStrings.title);
    expect(document['updated'], 'Actualizado 09:05');
    expect(_headings(_full), [
      'Presente',
      'Con fecha',
      'Foco',
      'Casos',
      'Por decidir 1 de 1',
      'Completa',
      'Para algún día 1 de 1',
    ]);
    expect(
      _blocks(_full).where((b) => b['newColumn'] == true).map((b) => b['text']),
      ['Foco', 'Completa'],
    );
  });

  test('con fecha: cuenta regresiva y día', () {
    expect(_section(_full, 'Con fecha'), [
      {
        'kind': BlockKind.row,
        'text': 'atrasada',
        'detail': 'Todoist · Lista',
        'side': 'vencido 08/01',
        'overdue': true,
      },
      {
        'kind': BlockKind.row,
        'text': 'lejana alta',
        'detail': 'Todoist · Lista',
        'side': 'en 10 días · 20/01',
      },
    ]);
  });

  test('hoy y en 1 día', () {
    final snapshot = DailySnapshot(
      tasks: [
        _task('a', due: _now),
        _task('b', due: DateTime(2030, 1, 11)),
      ],
    );

    expect(
      _section(snapshot, 'Con fecha').map((b) => b['side']),
      ['hoy', 'en 1 día · 11/01'],
    );
  });

  test('foco, casos, conteo y una a la vez', () {
    expect(_section(_full, 'Foco'), [
      {'kind': BlockKind.row, 'text': 'urgente', 'detail': 'Todoist · Lista'},
    ]);
    expect(_section(_full, 'Casos'), [
      {
        'kind': BlockKind.row,
        'text': 'uno',
        'detail': 'llamar',
        'side': '01/03',
      },
      {'kind': BlockKind.note, 'text': '1 sin próximo paso'},
      {'kind': BlockKind.note, 'text': 'Contada: 1'},
    ]);
    expect(_section(_full, 'Por decidir 1 de 1'), [
      {'kind': BlockKind.row, 'text': 'idea', 'detail': 'Todoist · P / Triage'},
    ]);
  });

  test('las listas completas piden recorte a dos líneas; lo demás no', () {
    expect(_section(_full, 'Completa'), [
      {'kind': BlockKind.row, 'text': 'titulo', 'clamp': true},
    ]);
    expect(
      _blocks(_full).where((b) => b['clamp'] == true),
      hasLength(1),
    );
  });

  test('sin nada que mostrar, las partes opcionales no aparecen', () {
    const snapshot = DailySnapshot(
      tasks: [],
      cases: [],
      presente: [],
      rules: _rules,
    );

    expect(_headings(snapshot), ['Presente', 'Con fecha', 'Foco', 'Casos']);
    expect(
      _section(snapshot, 'Presente').single['text'],
      DailyViewStrings.noPresente,
    );
    expect(
      _section(snapshot, 'Casos').single['text'],
      DailyViewStrings.noCases,
    );
  });

  test('fuente caída: aviso arriba y nunca dice que no hay', () {
    final snapshot = DailySnapshot(
      cases: const [],
      presente: const [],
      rules: _rules,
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
    expect(_section(snapshot, 'Con fecha'), [
      {'kind': BlockKind.note, 'text': DailyViewStrings.incomplete},
    ]);
    for (final title in ['Foco', 'Completa']) {
      expect(_section(snapshot, title), [
        {'kind': BlockKind.note, 'text': DailyViewStrings.noData},
      ]);
    }
  });

  test('cuenta las listas ocultas', () {
    final snapshot = DailySnapshot(
      presente: const [],
      cases: const [],
      tasks: [_task('x', list: 'Privada')],
      rules: const ListRules(hidden: {'Privada'}),
    );

    expect(
      _blocks(snapshot).last['text'],
      'Listas ocultas por configuración: 1',
    );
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
