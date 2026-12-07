/// Qué dice la vista en cada caso y en qué orden. La usan la app y el widget
/// de GNOME.
library;

import '../../1_domain/entities/case_entity.dart';
import '../../1_domain/entities/daily_snapshot.dart';
import '../../1_domain/usecases/daily_view/build_daily_view.dart';
import '../../3_utils/daily_view_constants.dart';
import '../widgets/daily_view/daily_view_format.dart';

const Set<SourceId> _taskSources = {
  SourceId.taskHub,
  SourceId.todoist,
  SourceId.reminders,
};

class ViewRow {
  final String text;
  final String? detail;
  final String? side;
  final bool overdue;

  /// Título de lista: si es largo se corta en dos líneas.
  final bool clamp;

  const ViewRow(
    this.text, {
    this.detail,
    this.side,
    this.overdue = false,
    this.clamp = false,
  });
}

/// Una parte de la pantalla. Sin [title] es una línea suelta.
class ViewSection {
  final String? title;
  final String? note;
  final List<ViewRow> rows;
  final String? footer;
  final bool newColumn;

  const ViewSection({
    this.title,
    this.note,
    this.rows = const [],
    this.footer,
    this.newColumn = false,
  });
}

/// De arriba abajo. Lo que cambia solo queda al final de cada columna, para
/// que nada se mueva debajo.
List<ViewSection> viewSections(DailyView view, DateTime now) => [
      _presente(view),
      _dated(view, now),
      _focus(view),
      ..._cases(view, now),
      for (final item in view.summaries)
        ViewSection(note: '${item.name}: ${item.count}'),
      if (view.hiddenCount > 0)
        ViewSection(note: hiddenListsText(view.hiddenCount)),
      ..._rotation(DailyViewStrings.undecided, view.undecided),
      ..._thirdColumn(view),
    ];

/// Una parte vacía solo dice "no hay" si sus fuentes respondieron.
/// [count] `null`: nunca hubo dato.
String? _note(
  DailyView view,
  Set<SourceId> sources,
  int? count,
  String emptyText,
) {
  if (count == null) return DailyViewStrings.noData;
  if (count > 0) return null;
  final affected = view.alerts.any((a) => sources.contains(a.source));
  return affected ? DailyViewStrings.incomplete : emptyText;
}

ViewSection _presente(DailyView view) => ViewSection(
      title: DailyViewStrings.presente,
      note: _note(
        view,
        {SourceId.presente},
        view.presente?.length,
        DailyViewStrings.noPresente,
      ),
      rows: [
        for (final line in view.presente ?? const <String>[]) ViewRow(line),
      ],
    );

ViewSection _dated(DailyView view, DateTime now) => ViewSection(
      title: DailyViewStrings.dated,
      note: _note(
        view,
        {..._taskSources, SourceId.cases},
        view.dated.length,
        DailyViewStrings.noDated,
      ),
      rows: [
        for (final item in view.dated)
          ViewRow(
            item.title,
            detail: item.origin,
            side: datedSide(item, now),
            overdue: item.overdue,
          ),
      ],
    );

ViewSection _focus(DailyView view) => ViewSection(
      title: DailyViewStrings.focus,
      newColumn: true,
      note: _note(
        view,
        _taskSources,
        view.focus?.length,
        DailyViewStrings.noFocus,
      ),
      rows: [
        for (final item in view.focus ?? const <ListItem>[])
          ViewRow(item.title, detail: item.origin),
      ],
    );

/// Si todos los casos ya salieron arriba, la parte no aparece.
List<ViewSection> _cases(DailyView view, DateTime now) {
  final rows = [
    for (final item in view.cases ?? const <CaseEntity>[]) _case(item, now),
  ];
  final withoutStep = view.casesWithoutStep;
  final note = _note(
    view,
    {SourceId.cases},
    view.caseTotal,
    DailyViewStrings.noCases,
  );
  if (note == null && rows.isEmpty && withoutStep == 0) return const [];
  return [
    ViewSection(
      title: DailyViewStrings.cases,
      note: note,
      rows: rows,
      footer: withoutStep == 0 ? null : casesWithoutStepText(withoutStep),
    ),
  ];
}

ViewRow _case(CaseEntity item, DateTime now) {
  final date = item.nextStepDate;
  return ViewRow(
    item.name,
    detail: item.nextStep,
    side: date == null ? null : formatDay(date, now),
  );
}

List<ViewSection> _rotation(
  String title,
  Rotation? rotation, {
  bool newColumn = false,
}) =>
    [
      if (rotation != null)
        ViewSection(
          title: DailyViewStrings.rotationTitle(
            title,
            rotation.position,
            rotation.total,
          ),
          rows: [
            ViewRow(rotation.item.title, detail: rotation.item.origin),
          ],
          newColumn: newColumn,
        ),
    ];

List<ViewSection> _thirdColumn(DailyView view) {
  final lists = <ViewSection>[];
  final affected = view.alerts.any((a) => _taskSources.contains(a.source));
  for (final list in view.lists) {
    final count = view.focus == null ? null : list.titles.length;
    // Una lista vacía no ocupa lugar, salvo que falte una fuente.
    if (count == 0 && !affected) continue;
    final note = _note(view, _taskSources, count, DailyViewStrings.incomplete);
    lists.add(
      ViewSection(
        title: list.name,
        note: note,
        rows: [
          for (final title in list.titles) ViewRow(title, clamp: true),
        ],
        newColumn: lists.isEmpty,
      ),
    );
  }
  return [
    ...lists,
    ..._rotation(
      DailyViewStrings.someday,
      view.someday,
      newColumn: lists.isEmpty,
    ),
  ];
}

String alertText(SourceAlert alert, DateTime now) {
  final text = '${alert.source.label}: ${alert.problem}';
  // La configuración no es un dato con hora.
  if (alert.source == SourceId.config) return text;
  final at = alert.lastDataAt;
  if (at == null) return '$text. ${DailyViewStrings.neverData}';
  return '$text. ${DailyViewStrings.lastData}: ${formatMoment(at, now)}';
}

/// Cuenta regresiva y, si no es hoy, el día.
String datedSide(DatedItem item, DateTime now) {
  final day = formatDay(item.day, now);
  if (item.overdue) return '${DailyViewStrings.overdue} $day';
  if (item.daysLeft == 0) return day;
  return '${DailyViewStrings.daysLeft(item.daysLeft)}'
      '${DailyViewConstants.originSeparator}$day';
}

String casesWithoutStepText(int count) =>
    '$count ${DailyViewStrings.noNextStep}';

String hiddenListsText(int count) => '${DailyViewStrings.hiddenLists}: $count';

String updatedText(DateTime at) =>
    '${DailyViewStrings.updated} ${formatTime(at)}';
