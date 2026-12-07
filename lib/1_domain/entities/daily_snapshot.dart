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

/// A qué grupo va cada lista. Cada nombre es una lista o `lista / sección`;
/// lo que no figura aquí se guarda y se cuenta.
class ListRules extends Equatable {
  /// No se muestran.
  final Set<String> hidden;

  /// Solo el conteo, aparte.
  final List<String> summarized;

  /// Su prioridad alta sin fecha va aparte de la de hoy.
  final Set<String> employment;

  /// Todos sus títulos, en este orden.
  final List<String> home;
  final Set<String> undecided;
  final List<String> ideas;

  const ListRules({
    this.hidden = const {},
    this.summarized = const [],
    this.employment = const {},
    this.home = const [],
    this.undecided = const {},
    this.ideas = const [],
  });

  @override
  List<Object?> get props =>
      [hidden, summarized, employment, home, undecided, ideas];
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
