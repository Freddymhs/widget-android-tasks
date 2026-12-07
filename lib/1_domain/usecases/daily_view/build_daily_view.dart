import '../../../3_utils/daily_view_constants.dart';
import '../../entities/case_entity.dart';
import '../../entities/daily_snapshot.dart';
import '../../entities/task_entity.dart';

/// Orden de declaración = orden de importancia.
enum _Priority { high, medium, low, none }

class DatedItem {
  final String title;

  /// Solo en el próximo paso de un caso.
  final String? caseName;
  final DateTime day;

  /// Negativo: ya venció.
  final int daysLeft;
  final int priorityRank;

  const DatedItem({
    required this.title,
    required this.day,
    required this.daysLeft,
    required this.priorityRank,
    this.caseName,
  });

  bool get overdue => daysLeft < 0;
}

class ListCount {
  final String name;
  final int count;

  const ListCount({required this.name, required this.count});
}

class DailyView {
  final List<String>? presente;
  final List<DatedItem> dated;

  /// Prioridad alta sin fecha que no es de empleo.
  final List<String> urgent;
  final List<String> employment;
  final List<String> home;
  final List<String> undecided;
  final List<String> ideas;

  /// Lo que no tiene otro lugar: solo se cuenta.
  final int later;
  final List<ListCount> summaries;

  /// Con próximo paso y fuera de lo fechado.
  final List<CaseEntity>? cases;
  final int casesWithoutStep;
  final int? caseTotal;

  /// `false`: nunca hubo tareas, que no es lo mismo que no tener.
  final bool hasTasks;
  final List<SourceAlert> alerts;

  const DailyView({
    required this.presente,
    required this.dated,
    required this.urgent,
    required this.employment,
    required this.home,
    required this.undecided,
    required this.ideas,
    required this.later,
    required this.summaries,
    required this.cases,
    required this.casesWithoutStep,
    required this.caseTotal,
    required this.hasTasks,
    required this.alerts,
  });
}

/// Reparte cada tarea en un solo lugar. No interpreta ni resume texto.
DailyView buildDailyView(DailySnapshot snapshot, DateTime now) {
  final rules = snapshot.rules;
  final tasks = snapshot.tasks;
  final cases = snapshot.cases;
  final dated = <DatedItem>[];
  final urgent = <String>[];
  final employment = <String>[];
  final home = {for (final name in rules.home) name: <String>[]};
  final undecided = <String>[];
  final ideas = {for (final name in rules.ideas) name: <String>[]};
  final later = <TaskEntity>[];
  final counts = {for (final name in rules.summarized) name: 0};

  for (final task in tasks ?? const <TaskEntity>[]) {
    // Lo recurrente es de la tarjeta «Ahora».
    if (_match(task, rules.hidden) != null) continue;
    if (task.completed || task.recurring) continue;

    final title = task.title.trim();
    final due = task.dueDate;
    final high = task.priority == _Priority.high.name;
    if (due != null) {
      final item = _datedItem(title, due, now, priority: task.priority);
      if (high || item.daysLeft <= DailyViewConstants.horizonDays) {
        dated.add(item);
        continue;
      }
    }
    final summarized = _match(task, rules.summarized);
    final homeName = _match(task, rules.home);
    final ideaName = _match(task, rules.ideas);
    if (summarized != null) {
      counts[summarized] = counts[summarized]! + 1;
    } else if (due == null && high) {
      final isJob = _match(task, rules.employment) != null;
      (isJob ? employment : urgent).add(title);
    } else if (homeName != null) {
      home[homeName]!.add(title);
    } else if (due != null) {
      // Entra a lo fechado cuando falten pocos días.
      later.add(task);
    } else if (_match(task, rules.undecided) != null) {
      undecided.add(title);
    } else if (ideaName != null) {
      ideas[ideaName]!.add(title);
    } else {
      later.add(task);
    }
  }

  final openCases = <CaseEntity>[];
  for (final item in cases ?? const <CaseEntity>[]) {
    final step = item.nextStep;
    if (step == null) continue;
    final date = item.nextStepDate;
    if (date != null) {
      final entry = _datedItem(step, date, now, caseName: item.name);
      if (entry.daysLeft <= DailyViewConstants.horizonDays) {
        dated.add(entry);
        continue;
      }
    }
    openCases.add(item);
  }

  return DailyView(
    presente: snapshot.presente,
    dated: dated..sort(_compareDated),
    urgent: urgent,
    employment: employment,
    home: _unique(home.values),
    undecided: undecided,
    ideas: _unique(ideas.values),
    later: later.length,
    summaries: [
      for (final entry in counts.entries)
        if (entry.value > 0) ListCount(name: entry.key, count: entry.value),
    ],
    cases: cases == null ? null : (openCases..sort(_compareCases)),
    casesWithoutStep: cases?.where((item) => item.nextStep == null).length ?? 0,
    caseTotal: cases?.length,
    hasTasks: tasks != null,
    alerts: snapshot.alerts,
  );
}

/// En el orden de la configuración y sin títulos idénticos.
List<String> _unique(Iterable<List<String>> groups) =>
    {for (final titles in groups) ...titles}.toList();

/// En UTC para que un cambio de horario no robe un día.
int _daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;

int _rank(String priority) =>
    (_Priority.values.asNameMap()[priority] ?? _Priority.none).index;

DatedItem _datedItem(
  String title,
  DateTime date,
  DateTime now, {
  String priority = '',
  String? caseName,
}) =>
    DatedItem(
      title: title,
      caseName: caseName,
      day: DateTime(date.year, date.month, date.day),
      daysLeft: _daysBetween(now, date),
      priorityRank: _rank(priority),
    );

int _compareDated(DatedItem a, DatedItem b) {
  final byDay = a.day.compareTo(b.day);
  if (byDay != 0) return byDay;
  final byPriority = a.priorityRank.compareTo(b.priorityRank);
  return byPriority != 0 ? byPriority : a.title.compareTo(b.title);
}

/// Fechas ausentes al final.
int _compareCases(CaseEntity a, CaseEntity b) {
  final first = a.nextStepDate;
  final second = b.nextStepDate;
  if (first != null && second != null) {
    final byDate = first.compareTo(second);
    if (byDate != 0) return byDate;
  } else if (first != second) {
    return first == null ? 1 : -1;
  }
  return a.name.compareTo(b.name);
}

String _listName(TaskEntity task) => task.list ?? DailyViewStrings.noList;

String _listPath(TaskEntity task) {
  final section = task.section;
  if (section == null) return _listName(task);
  return '${_listName(task)}${DailyViewConstants.sectionSeparator}$section';
}

/// Nombrar una lista incluye sus secciones.
String? _match(TaskEntity task, Iterable<String> names) {
  final list = _listName(task);
  final path = _listPath(task);
  for (final name in names) {
    if (name == list || name == path) return name;
  }
  return null;
}
