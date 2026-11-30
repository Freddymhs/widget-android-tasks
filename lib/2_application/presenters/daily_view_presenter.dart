/// Qué dice la vista en cada caso. La usan la app y el widget de GNOME.
library;

import '../../1_domain/entities/daily_snapshot.dart';
import '../../1_domain/usecases/daily_view/build_daily_view.dart';
import '../../3_utils/daily_view_constants.dart';
import '../widgets/daily_view/daily_view_format.dart';

const Set<SourceId> _taskSources = {
  SourceId.taskHub,
  SourceId.todoist,
  SourceId.reminders,
};

enum DailySection {
  presente(
    DailyViewStrings.presente,
    DailyViewStrings.noPresente,
    {SourceId.presente},
  ),
  dated(
    DailyViewStrings.dated,
    DailyViewStrings.noDated,
    {..._taskSources, SourceId.cases},
  ),
  cases(DailyViewStrings.cases, DailyViewStrings.noCases, {SourceId.cases}),
  lists(DailyViewStrings.lists, DailyViewStrings.noLists, _taskSources);

  const DailySection(this.title, this.emptyText, this.sources);

  final String title;
  final String emptyText;
  final Set<SourceId> sources;
}

/// Una parte vacía solo dice "no hay" si sus fuentes respondieron.
/// [count] `null`: nunca hubo dato.
String? sectionNote(DailyView view, DailySection section, int? count) {
  if (count == null) return DailyViewStrings.noData;
  if (count > 0) return null;
  final affected = view.alerts.any((a) => section.sources.contains(a.source));
  return affected ? DailyViewStrings.incomplete : section.emptyText;
}

String alertText(SourceAlert alert, DateTime now) {
  final text = '${alert.source.label}: ${alert.problem}';
  // La configuración no es un dato con hora.
  if (alert.source == SourceId.config) return text;
  final at = alert.lastDataAt;
  if (at == null) return '$text. ${DailyViewStrings.neverData}';
  return '$text. ${DailyViewStrings.lastData}: ${formatMoment(at, now)}';
}

String datedDay(DatedItem item, DateTime now) {
  final day = formatDay(item.day, now);
  return item.overdue ? '${DailyViewStrings.overdue} $day' : day;
}

String hiddenListsText(int count) => '${DailyViewStrings.hiddenLists}: $count';

String updatedText(DateTime at) =>
    '${DailyViewStrings.updated} ${formatTime(at)}';
