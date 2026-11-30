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
  final bool overdue;
  final int priorityRank;

  const DatedItem({
    required this.title,
    required this.origin,
    required this.day,
    required this.overdue,
    required this.priorityRank,
  });
}

class ListGroup {
  final String label;
  final List<TaskEntity> tasks;

  const ListGroup({required this.label, required this.tasks});
}

class DailyView {
  final List<String>? presente;
  final List<DatedItem> dated;
  final List<CaseEntity>? cases;
  final List<ListGroup>? lists;
  final int hiddenCount;
  final List<SourceAlert> alerts;

  const DailyView({
    required this.presente,
    required this.dated,
    required this.cases,
    required this.lists,
    required this.hiddenCount,
    required this.alerts,
  });
}

/// Ordena y agrupa. No interpreta ni resume texto.
DailyView buildDailyView(DailySnapshot snapshot, DateTime now) {
  final today = _dayOf(now);
  final horizon = DateTime(
    today.year,
    today.month,
    today.day + DailyViewConstants.horizonDays,
  );
  final tasks = snapshot.tasks;
  final visible = <TaskEntity>[];
  final hidden = <String>{};
  for (final task in tasks ?? const <TaskEntity>[]) {
    if (_isHidden(task, snapshot.hiddenLists)) {
      hidden.add(_groupLabel(task));
    } else {
      visible.add(task);
    }
  }
  final pending = visible.where((t) => !t.completed).toList();

  return DailyView(
    presente: snapshot.presente,
    dated: _datedItems(pending, snapshot.cases ?? const [], today, horizon),
    cases: _sortedCases(snapshot.cases),
    lists: tasks == null ? null : _groups(pending),
    hiddenCount: hidden.length,
    alerts: snapshot.alerts,
  );
}

DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

int _rank(String priority) =>
    (_Priority.values.asNameMap()[priority] ?? _Priority.none).index;

/// Fechas ausentes al final.
int _compareDates(DateTime? a, DateTime? b) {
  if (a == null || b == null) {
    if (a == b) return 0;
    return a == null ? 1 : -1;
  }
  return a.compareTo(b);
}

List<DatedItem> _datedItems(
  List<TaskEntity> tasks,
  List<CaseEntity> cases,
  DateTime today,
  DateTime horizon,
) {
  final items = <DatedItem>[];
  void add(String title, String origin, DateTime date, String priority) {
    final day = _dayOf(date);
    if (day.isAfter(horizon)) return;
    items.add(
      DatedItem(
        title: title,
        origin: origin,
        day: day,
        overdue: day.isBefore(today),
        priorityRank: _rank(priority),
      ),
    );
  }

  for (final task in tasks) {
    final due = task.dueDate;
    if (due == null || task.recurring) continue;
    add(task.title, _groupLabel(task), due, task.priority);
  }
  for (final item in cases) {
    final date = item.nextStepDate;
    final step = item.nextStep;
    if (date == null || step == null) continue;
    final origin = '${DailyViewStrings.caseOrigin}'
        '${DailyViewConstants.originSeparator}${item.name}';
    add(step, origin, date, _Priority.none.name);
  }

  return items
    ..sort((a, b) {
      final byDay = a.day.compareTo(b.day);
      if (byDay != 0) return byDay;
      final byPriority = a.priorityRank.compareTo(b.priorityRank);
      return byPriority != 0 ? byPriority : a.title.compareTo(b.title);
    });
}

List<CaseEntity>? _sortedCases(List<CaseEntity>? cases) {
  if (cases == null) return null;
  return [...cases]..sort((a, b) {
      final byDate = _compareDates(a.nextStepDate, b.nextStepDate);
      return byDate != 0 ? byDate : a.name.compareTo(b.name);
    });
}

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

/// Ocultar una lista oculta también sus secciones.
bool _isHidden(TaskEntity task, Set<String> hidden) =>
    hidden.contains(_listName(task)) || hidden.contains(_listPath(task));

List<ListGroup> _groups(List<TaskEntity> tasks) {
  final byLabel = <String, List<TaskEntity>>{};
  for (final task in tasks) {
    byLabel.putIfAbsent(_groupLabel(task), () => []).add(task);
  }
  final labels = byLabel.keys.toList()..sort();
  return [
    for (final label in labels)
      ListGroup(
        label: label,
        tasks: byLabel[label]!
          ..sort((a, b) {
            final byDate = _compareDates(a.dueDate, b.dueDate);
            if (byDate != 0) return byDate;
            return _rank(a.priority).compareTo(_rank(b.priority));
          }),
      ),
  ];
}
