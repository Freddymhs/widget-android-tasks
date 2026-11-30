import 'package:flutter_test/flutter_test.dart';
import 'package:widget_android_tasks/1_domain/entities/case_entity.dart';
import 'package:widget_android_tasks/1_domain/entities/daily_snapshot.dart';
import 'package:widget_android_tasks/1_domain/entities/task_entity.dart';
import 'package:widget_android_tasks/1_domain/usecases/daily_view/build_daily_view.dart';
import 'package:widget_android_tasks/2_application/presenters/desktop_widget_document.dart';
import 'package:widget_android_tasks/3_utils/daily_view_constants.dart';
import 'package:widget_android_tasks/3_utils/desktop_widget_constants.dart';

final _now = DateTime(2030, 1, 10, 9, 5);

TaskEntity _task(String title, {DateTime? due, String list = 'Lista'}) =>
    TaskEntity(
      id: title,
      title: title,
      source: 'todoist',
      priority: 'none',
      completed: false,
      list: list,
      dueDate: due,
    );

Map<String, Object> _document(DailySnapshot snapshot) =>
    buildDesktopWidgetDocument(buildDailyView(snapshot, _now), _now);

List<Map<String, Object>> _blocks(DailySnapshot snapshot) =>
    _document(snapshot)['blocks']! as List<Map<String, Object>>;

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

void main() {
  test('cabecera: formato, título, hora y las cuatro partes en orden', () {
    final document = _document(_empty);

    expect(document['schema'], DesktopWidgetConstants.schema);
    expect(document['title'], DailyViewStrings.title);
    expect(document['updated'], 'Actualizado 09:05');
    expect(
      _blocks(_empty)
          .where((b) => b['kind'] == BlockKind.heading)
          .map((b) => b['text']),
      ['Presente', 'Con fecha', 'Casos', 'Listas'],
    );
  });

  test('presente, con fecha, casos y listas con conteo', () {
    final snapshot = DailySnapshot(
      presente: const ['recordar esto'],
      tasks: [
        _task('atrasada', due: DateTime(2030, 1, 8)),
        _task('suelta'),
      ],
      cases: [
        CaseEntity(
          name: 'uno',
          nextStep: 'llamar',
          nextStepDate: DateTime(2030, 1, 10),
        ),
        const CaseEntity(name: 'dos'),
      ],
    );

    expect(_section(snapshot, 'Presente'), [
      {'kind': BlockKind.row, 'text': 'recordar esto', 'wrap': true},
    ]);
    expect(_section(snapshot, 'Con fecha').first, {
      'kind': BlockKind.row,
      'text': 'atrasada',
      'detail': 'Todoist · Lista',
      'side': 'vencido 08/01',
      'overdue': true,
    });
    expect(_section(snapshot, 'Casos'), [
      {
        'kind': BlockKind.row,
        'text': 'uno',
        'detail': 'llamar',
        'side': 'hoy',
      },
      {'kind': BlockKind.row, 'text': 'dos', 'detail': 'sin próximo paso'},
    ]);
    expect(_section(snapshot, 'Listas'), [
      {'kind': BlockKind.row, 'text': 'Todoist · Lista', 'side': '2'},
    ]);
  });

  test('lo que no cabe se cuenta en vez de desaparecer', () {
    const extra = 3;
    final snapshot = DailySnapshot(
      presente: const [],
      tasks: [
        for (var i = 0; i < DesktopWidgetConstants.maxUpcoming + extra; i++)
          _task('t$i', due: _now, list: 'L$i'),
      ],
      cases: [
        for (var i = 0; i < DesktopWidgetConstants.maxCases + extra; i++)
          CaseEntity(name: 'c$i'),
      ],
    );

    final dated = _section(snapshot, 'Con fecha');
    expect(dated, hasLength(DesktopWidgetConstants.maxUpcoming + 1));
    expect(dated.last, {'kind': BlockKind.more, 'text': '+3 más'});
    expect(_section(snapshot, 'Casos').last['text'], '+3 más');
    final lists = _section(snapshot, 'Listas');
    expect(lists, hasLength(DesktopWidgetConstants.maxLists + 1));
  });

  /// Tareas vencidas y de hoy, cada una en su lista.
  DailySnapshot crowded({
    required int overdue,
    required int today,
    int upcoming = 0,
    List<SourceAlert> alerts = const [],
  }) =>
      DailySnapshot(
        presente: const [],
        tasks: [
          for (var i = 0; i < overdue; i++)
            _task('v$i', due: DateTime(2030, 1, 8), list: 'V$i'),
          for (var i = 0; i < today; i++) _task('h$i', due: _now, list: 'H$i'),
          for (var i = 0; i < upcoming; i++)
            _task('p$i', due: DateTime(2030, 1, 12), list: 'P$i'),
        ],
        cases: [for (var i = 0; i < 7; i++) CaseEntity(name: 'c$i')],
        alerts: alerts,
      );

  test('lo vencido no tapa lo de hoy ni lo próximo', () {
    final dated = _section(
      crowded(overdue: 13, today: 3, upcoming: 3),
      'Con fecha',
    );

    expect(dated.map((b) => b['text']), [
      'v0', 'v1', 'v10', 'v11', 'v12', //
      '+8 vencidas más',
      'h0', 'h1', 'h2', 'p0', 'p1', 'p2',
    ]);
  });

  test('una sola vencida de más va en singular; lo próximo se cuenta', () {
    final dated = _section(crowded(overdue: 6, today: 10), 'Con fecha');

    expect(dated[5], {'kind': BlockKind.more, 'text': '+1 vencida más'});
    expect(dated.last, {'kind': BlockKind.more, 'text': '+2 más'});
    expect(dated, hasLength(5 + 1 + 8 + 1));
  });

  int rows(DailySnapshot snapshot, String title) =>
      _section(snapshot, title).where((b) => b['kind'] == BlockKind.row).length;

  test('con «Con fecha» llena, Casos y Listas ceden filas', () {
    final full = crowded(overdue: 13, today: 9);

    expect(rows(full, 'Casos'), 4);
    expect(rows(full, 'Listas'), 3);
    expect(_section(full, 'Casos').last['text'], '+3 más');
  });

  test('a medio llenar, Listas recibe justo lo que queda', () {
    final half = crowded(overdue: 5, today: 6);

    expect(rows(half, 'Casos'), DesktopWidgetConstants.maxCases);
    expect(rows(half, 'Listas'), 7);
  });

  test('los avisos también ocupan sitio, hasta un mínimo', () {
    const alert = SourceAlert(SourceId.reminders, 'sin tareas');
    final full = crowded(overdue: 13, today: 9, alerts: [alert, alert]);

    expect(rows(full, 'Casos'), DesktopWidgetConstants.minCases);
    expect(rows(full, 'Listas'), DesktopWidgetConstants.minLists);
  });

  test('fuente caída: aviso arriba con la hora del último dato', () {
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
    expect(_section(snapshot, 'Con fecha'), [
      {'kind': BlockKind.note, 'text': DailyViewStrings.incomplete},
    ]);
    expect(_section(snapshot, 'Listas'), [
      {'kind': BlockKind.note, 'text': DailyViewStrings.noData},
    ]);
  });

  test('vacío sin fallas dice que no hay, no que falta', () {
    expect(
      _section(_empty, 'Presente').single['text'],
      DailyViewStrings.noPresente,
    );
  });

  test('cuenta las listas ocultas', () {
    final snapshot = DailySnapshot(
      presente: const [],
      cases: const [],
      tasks: [_task('x', list: 'Privada')],
      hiddenLists: const {'Privada'},
    );

    expect(
      _section(snapshot, 'Listas').last['text'],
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
