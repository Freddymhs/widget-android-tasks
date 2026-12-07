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

/// Qué hacer con cada lista. Cada nombre es una lista o `lista / sección`;
/// lo que no figura aquí se muestra igual.
class ListRules extends Equatable {
  /// No se muestran.
  final Set<String> hidden;

  /// Todos sus títulos, en este orden.
  final List<String> full;

  /// Solo el conteo.
  final List<String> summarized;

  /// Se ven de a una, aparte de lo demás.
  final Set<String> undecided;

  const ListRules({
    this.hidden = const {},
    this.full = const [],
    this.summarized = const [],
    this.undecided = const {},
  });

  @override
  List<Object?> get props => [hidden, full, summarized, undecided];
}

/// Lo que entregaron las fuentes. `null` significa "nunca hubo dato",
/// distinto de una lista vacía.
class DailySnapshot extends Equatable {
  final List<TaskEntity>? tasks;
  final List<CaseEntity>? cases;
  final List<String>? presente;
  final ListRules rules;
  final List<SourceAlert> alerts;

  const DailySnapshot({
    this.tasks,
    this.cases,
    this.presente,
    this.rules = const ListRules(),
    this.alerts = const [],
  });

  @override
  List<Object?> get props => [tasks, cases, presente, rules, alerts];
}
