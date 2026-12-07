import '../../../3_utils/daily_view_constants.dart';
import '../../entities/case_entity.dart';
import '../../entities/daily_snapshot.dart';
import '../../entities/task_entity.dart';

/// Orden de declaración = orden de importancia.
enum _Priority { high, medium, low, none }

class DatedItem {
  final String title;
  final String origin;
  final DateTime day;

  /// Negativo: ya venció.
  final int daysLeft;
  final int priorityRank;

  const DatedItem({
    required this.title,
    required this.origin,
    required this.day,
    required this.daysLeft,
    required this.priorityRank,
  });

  bool get overdue => daysLeft < 0;
}

class ListItem {
  final String title;
  final String origin;

  const ListItem({required this.title, required this.origin});
}

class TitleList {
  final String name;
  final List<String> titles;

  const TitleList({required this.name, required this.titles});
}

class ListCount {
  final String name;
  final int count;

  const ListCount({required this.name, required this.count});
}

/// El ítem que toca ahora de un grupo que se ve de a uno.
class Rotation {
  final ListItem item;
  final int position;
  final int total;

  const Rotation({
    required this.item,
    required this.position,
    required this.total,
  });
}

class DailyView {
  final List<String>? presente;
  final List<DatedItem> dated;

  /// `null`: nunca hubo tareas.
  final List<ListItem>? focus;
  final List<TitleList> lists;
  final List<ListCount> summaries;

  /// Con próximo paso y fuera de «Con fecha».
  final List<CaseEntity>? cases;
  final int casesWithoutStep;
  final int? caseTotal;
  final Rotation? undecided;
  final Rotation? someday;
  final int hiddenCount;
  final List<SourceAlert> alerts;

  const DailyView({
    required this.presente,
    required this.dated,
    required this.focus,
    required this.lists,
    required this.summaries,
    required this.cases,
    required this.casesWithoutStep,
    required this.caseTotal,
    required this.undecided,
    required this.someday,
    required this.hiddenCount,
    required this.alerts,
  });
}

/// Reparte cada tarea en un solo lugar. No interpreta ni resume texto.
DailyView buildDailyView(DailySnapshot snapshot, DateTime now) {
  final rules = snapshot.rules;
  final tasks = snapshot.tasks;
  final cases = snapshot.cases;
  final dated = <DatedItem>[];
  final focus = <ListItem>[];
  final full = {for (final name in rules.full) name: <String>{}};
  final counts = {for (final name in rules.summarized) name: 0};
  final undecided = <TaskEntity>[];
  final someday = <TaskEntity>[];
  final hidden = <String>{};

  for (final task in tasks ?? const <TaskEntity>[]) {
    if (_match(task, rules.hidden) != null) {
      hidden.add(_groupLabel(task));
      continue;
    }
    // Lo recurrente es de la tarjeta «Ahora».
    if (task.completed || task.recurring) continue;

    final due = task.dueDate;
    final high = task.priority == _Priority.high.name;
    if (due != null) {
      final item = _datedItem(
        task.title,
        _groupLabel(task),
        due,
        now,
        priority: task.priority,
      );
      if (high || item.daysLeft <= DailyViewConstants.horizonDays) {
        dated.add(item);
        continue;
      }
    }
    final summarized = _match(task, rules.summarized);
    if (summarized != null) {
      counts[summarized] = counts[summarized]! + 1;
      continue;
    }
    final room = focus.length < DailyViewConstants.focusLimit;
    if (due == null && high && room) {
      focus.add(_listItem(task));
      continue;
    }
    final fullName = _match(task, rules.full);
    if (fullName != null) {
      full[fullName]!.add(task.title.trim());
    } else if (due != null) {
      // Entra a «Con fecha» cuando falten pocos días.
      continue;
    } else if (_match(task, rules.undecided) != null) {
      undecided.add(task);
    } else {
      someday.add(task);
    }
  }

  final openCases = <CaseEntity>[];
  for (final item in cases ?? const <CaseEntity>[]) {
    final step = item.nextStep;
    if (step == null) continue;
    final date = item.nextStepDate;
    if (date != null) {
      final origin = '${DailyViewStrings.caseOrigin}'
          '${DailyViewConstants.originSeparator}${item.name}';
      final entry = _datedItem(step, origin, date, now);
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
    focus: tasks == null ? null : focus,
    lists: [
      for (final entry in full.entries)
        TitleList(name: entry.key, titles: entry.value.toList()),
    ],
    summaries: [
      for (final entry in counts.entries)
        if (entry.value > 0) ListCount(name: entry.key, count: entry.value),
    ],
    cases: cases == null ? null : (openCases..sort(_compareCases)),
    casesWithoutStep: cases?.where((item) => item.nextStep == null).length ?? 0,
    caseTotal: cases?.length,
    undecided: _rotate(undecided, now),
    someday: _rotate(someday, now),
    hiddenCount: hidden.length,
    alerts: snapshot.alerts,
  );
}

/// En UTC para que un cambio de horario no robe un día.
int _daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;

int _rank(String priority) =>
    (_Priority.values.asNameMap()[priority] ?? _Priority.none).index;

DatedItem _datedItem(
  String title,
  String origin,
  DateTime date,
  DateTime now, {
  String priority = '',
}) =>
    DatedItem(
      title: title,
      origin: origin,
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

/// La hora elige: avanza uno por cada refresco normal, sin guardar nada.
Rotation? _rotate(List<TaskEntity> tasks, DateTime now) {
  if (tasks.isEmpty) return null;
  final ordered = [...tasks]..sort((a, b) => a.id.compareTo(b.id));
  final turn = now.millisecondsSinceEpoch ~/
      DailyViewConstants.refreshInterval.inMilliseconds;
  final index = turn % ordered.length;
  return Rotation(
    item: _listItem(ordered[index]),
    position: index + 1,
    total: ordered.length,
  );
}

ListItem _listItem(TaskEntity task) =>
    ListItem(title: task.title, origin: _groupLabel(task));

String _sourceLabel(String source) =>
    SourceId.values.asNameMap()[source]?.label ?? source;

String _listName(TaskEntity task) => task.list ?? DailyViewStrings.noList;

String _listPath(TaskEntity task) {
  final section = task.section;
  if (section == null) return _listName(task);
  return '${_listName(task)}${DailyViewConstants.sectionSeparator}$section';
}

String _groupLabel(TaskEntity task) => '${_sourceLabel(task.source)}'
    '${DailyViewConstants.originSeparator}${_listPath(task)}';

/// Nombrar una lista incluye sus secciones.
String? _match(TaskEntity task, Iterable<String> names) {
  final list = _listName(task);
  final path = _listPath(task);
  for (final name in names) {
    if (name == list || name == path) return name;
  }
  return null;
}
