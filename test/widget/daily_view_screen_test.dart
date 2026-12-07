import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widget_android_tasks/1_domain/entities/case_entity.dart';
import 'package:widget_android_tasks/1_domain/entities/daily_snapshot.dart';
import 'package:widget_android_tasks/1_domain/entities/task_entity.dart';
import 'package:widget_android_tasks/1_domain/repositories/daily_view_repository.dart';
import 'package:widget_android_tasks/2_application/bloc/daily_view/daily_view_cubit.dart';
import 'package:widget_android_tasks/2_application/screens/daily_view_screen.dart';

class _FakeRepository implements DailyViewRepository {
  _FakeRepository(this.snapshot);

  DailySnapshot snapshot;
  int loads = 0;

  @override
  Future<DailySnapshot> load() async {
    loads++;
    return snapshot;
  }
}

final _now = DateTime(2030, 1, 10, 18);

Future<_FakeRepository> _pump(
  WidgetTester tester,
  DailySnapshot snapshot,
) async {
  tester.view.physicalSize = const Size(1000, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = _FakeRepository(snapshot);
  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider(
        create: (_) => DailyViewCubit(repository, clock: () => _now),
        child: const DailyViewScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

const _empty = DailySnapshot(tasks: [], cases: [], presente: []);

void main() {
  testWidgets('los mismos grupos que el widget, en orden', (t) async {
    await _pump(
      t,
      DailySnapshot(
        presente: const ['linea presente'],
        rules: const ListRules(home: ['Casa']),
        tasks: [
          TaskEntity(
            id: '1',
            title: 'tarea con fecha',
            source: 'todoist',
            priority: 'none',
            list: 'Proyecto A',
            dueDate: DateTime(2030, 1, 11),
            completed: false,
          ),
          const TaskEntity(
            id: '2',
            title: 'algo de casa',
            source: 'todoist',
            priority: 'none',
            list: 'Casa',
            completed: false,
          ),
        ],
        cases: const [CaseEntity(name: 'ejemplo')],
      ),
    );

    final tops = ['HOY', 'CASA Y COMPRAS', 'Presente: linea presente']
        .map((title) => t.getTopLeft(find.text(title)).dy)
        .toList();
    expect(tops, [...tops]..sort());
    expect(find.text('en 1 día · 11/01'), findsOneWidget);
    expect(find.text('1 sin próximo paso'), findsOneWidget);
    expect(find.text('algo de casa'), findsOneWidget);
  });

  testWidgets('todo responde y no hay nada: lo dice sin avisos', (t) async {
    await _pump(t, _empty);

    expect(find.text('Nada marcado #presente'), findsOneWidget);
    expect(find.text('Nada con fecha ni urgente'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber), findsNothing);
  });

  testWidgets('fuentes apagadas sin dato: nunca dice que no hay', (t) async {
    await _pump(
      t,
      const DailySnapshot(
        alerts: [
          SourceAlert(SourceId.taskHub, 'no responde'),
          SourceAlert(SourceId.cases, 'no responde'),
          SourceAlert(SourceId.presente, 'no responde'),
        ],
      ),
    );

    expect(
      find.text('task-hub: no responde. Sin dato anterior'),
      findsOneWidget,
    );
    expect(find.text('Sin datos: la fuente no respondió'), findsNWidgets(3));
    expect(find.text('Nada marcado #presente'), findsNothing);
    expect(find.text('Sin casos'), findsNothing);
    expect(find.textContaining('Nada con fecha'), findsNothing);
  });

  testWidgets('dato viejo: aviso con la hora del último dato', (t) async {
    await _pump(
      t,
      DailySnapshot(
        tasks: const [],
        cases: const [],
        presente: const [],
        alerts: [
          SourceAlert(
            SourceId.taskHub,
            'no responde',
            lastDataAt: DateTime(2030, 1, 10, 7, 5),
          ),
          SourceAlert(
            SourceId.presente,
            'no responde',
            lastDataAt: DateTime(2030, 1, 8, 22, 40),
          ),
        ],
      ),
    );

    expect(
      find.text('task-hub: no responde. Último dato: 07:05'),
      findsOneWidget,
    );
    expect(
      find.text('Presente: no responde. Último dato: 08/01 22:40'),
      findsOneWidget,
    );
    expect(find.textContaining('Nada con fecha'), findsNothing);
    expect(find.text('Nada marcado #presente'), findsNothing);
  });

  testWidgets('se recarga solo y con el botón', (t) async {
    final repository = await _pump(t, _empty);
    expect(repository.loads, 1);

    await t.pump(const Duration(minutes: 5));
    expect(repository.loads, 2);

    await t.tap(find.byIcon(Icons.refresh));
    await t.pumpAndSettle();
    expect(repository.loads, 3);
    expect(find.text('Actualizado 18:00'), findsOneWidget);
  });
}
