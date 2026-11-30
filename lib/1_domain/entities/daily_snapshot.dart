import 'package:equatable/equatable.dart';

import 'case_entity.dart';
import 'task_entity.dart';

enum SourceId {
  config('Configuración'),
  taskHub('task-hub'),
  todoist('Todoist'),
  reminders('Reminders'),
  cases('Casos'),
  presente('Presente');

  const SourceId(this.label);

  final String label;
}

/// Una fuente que no respondió como se esperaba.
class SourceAlert extends Equatable {
  final SourceId source;
  final String problem;
  final DateTime? lastDataAt;

  const SourceAlert(this.source, this.problem, {this.lastDataAt});

  @override
  List<Object?> get props => [source, problem, lastDataAt];
}

/// Lo que entregaron las fuentes. `null` significa "nunca hubo dato",
/// distinto de una lista vacía.
class DailySnapshot extends Equatable {
  final List<TaskEntity>? tasks;
  final List<CaseEntity>? cases;
  final List<String>? presente;
  final Set<String> hiddenLists;
  final List<SourceAlert> alerts;

  const DailySnapshot({
    this.tasks,
    this.cases,
    this.presente,
    this.hiddenLists = const {},
    this.alerts = const [],
  });

  @override
  List<Object?> get props => [tasks, cases, presente, hiddenLists, alerts];
}
