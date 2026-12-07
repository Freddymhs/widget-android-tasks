/// Qué dice la vista en cada caso y en qué orden. La usan la app y el widget
/// de GNOME.
library;

import '../../1_domain/entities/case_entity.dart';
import '../../1_domain/entities/daily_snapshot.dart';
import '../../1_domain/usecases/daily_view/build_daily_view.dart';
import '../../3_utils/daily_view_constants.dart';
import '../widgets/daily_view/daily_view_format.dart';

const Set<SourceId> _todaySources = {
  SourceId.taskHub,
  SourceId.todoist,
  SourceId.reminders,
  SourceId.cases,
};

const int _todayLines = 2;
const int _listLines = 1;

final RegExp _filler = RegExp(
  DailyViewConstants.fillerStart,
  caseSensitive: false,
  unicode: true,
);

class ViewRow {
  final String text;
  final String? side;
  final bool overdue;

  /// Lo que no quepa en estas líneas se corta con «…».
  final int lines;

  /// Lo de hoy: lo primero que se lee.
  final bool large;

  const ViewRow(
    this.text, {
    this.side,
    this.overdue = false,
    this.lines = _listLines,
    this.large = false,
  });
}

/// Una parte de la pantalla. Sin [title] es una línea suelta.
class ViewSection {
  final String? title;
  final String? note;
  final List<ViewRow> rows;
  final bool newColumn;

  /// Desde aquí, lo chico de abajo.
  final bool startsFooter;

  const ViewSection({
    this.title,
    this.note,
    this.rows = const [],
    this.newColumn = false,
    this.startsFooter = false,
  });
}

/// Hoy a lo ancho, tres columnas debajo y un pie.
List<ViewSection> viewSections(DailyView view, DateTime now) {
  final columns = [
    [
      ..._group(DailyViewStrings.employment, view.employment),
      ..._group(DailyViewStrings.home, view.home),
    ],
    _group(
      DailyViewStrings.undecided(view.undecided.length),
      view.undecided.map(withoutFiller).toList(),
    ),
    [
      ..._group(DailyViewStrings.ideas, view.ideas),
      if (view.later > 0)
        ViewSection(title: DailyViewStrings.later(view.later)),
    ],
  ];
  return [
    _today(view, now),
    for (final column in columns) ..._startColumn(column),
    ..._footer(view, now),
  ];
}

/// El título sin arranques como «tengo que»; entero si no queda nada.
String withoutFiller(String title) {
  final rest = _stripFiller(title);
  if (rest == title || rest.trim().isEmpty) return title;
  return '${rest[0].toUpperCase()}${rest.substring(1)}';
}

String _stripFiller(String text) => _filler.hasMatch(text)
    ? _stripFiller(text.replaceFirst(_filler, ''))
    : text;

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

ViewSection _today(DailyView view, DateTime now) {
  final rows = [
    for (final item in view.dated) _datedRow(item, now),
    for (final title in view.urgent)
      ViewRow(title, lines: _todayLines, large: true),
  ];
  final known = view.hasTasks || rows.isNotEmpty;
  return ViewSection(
    title: DailyViewStrings.todayGroup,
    note: _note(
      view,
      _todaySources,
      known ? rows.length : null,
      DailyViewStrings.noToday,
    ),
    rows: rows,
  );
}

ViewRow _datedRow(DatedItem item, DateTime now) {
  final name = item.caseName;
  return ViewRow(
    name == null ? item.title : '$name: ${item.title}',
    side: datedSide(item, now),
    overdue: item.overdue,
    lines: _todayLines,
    large: true,
  );
}

/// Un grupo vacío no ocupa lugar: la falta de una fuente se avisa arriba.
List<ViewSection> _group(String title, List<String> titles) => [
      if (titles.isNotEmpty)
        ViewSection(
          title: title,
          rows: [for (final text in titles) ViewRow(text)],
        ),
    ];

List<ViewSection> _startColumn(List<ViewSection> sections) => [
      for (var i = 0; i < sections.length; i++)
        ViewSection(
          title: sections[i].title,
          rows: sections[i].rows,
          newColumn: i == 0,
        ),
    ];

List<ViewSection> _footer(DailyView view, DateTime now) {
  final presente = view.presente;
  final presenteNote = _note(
    view,
    {SourceId.presente},
    presente?.length,
    DailyViewStrings.noPresente,
  );
  final casesNote = _note(
    view,
    {SourceId.cases},
    view.caseTotal,
    DailyViewStrings.noCases,
  );
  final withoutStep = view.casesWithoutStep;
  final lines = [
    if (presenteNote != null) presenteNote,
    for (final line in presente ?? const <String>[])
      '${DailyViewStrings.presente}: $line',
    // Sin ningún caso no hace falta decirlo; sin dato, sí.
    if (casesNote != null && casesNote != DailyViewStrings.noCases) casesNote,
    for (final item in view.cases ?? const <CaseEntity>[])
      [
        '${item.name}: ${item.nextStep}',
        if (item.nextStepDate != null) formatDay(item.nextStepDate!, now),
      ].join(DailyViewConstants.originSeparator),
    if (withoutStep > 0) casesWithoutStepText(withoutStep),
    for (final item in view.summaries) '${item.name}: ${item.count}',
  ];
  return [
    for (var i = 0; i < lines.length; i++)
      ViewSection(note: lines[i], startsFooter: i == 0),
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

String updatedText(DateTime at) =>
    '${DailyViewStrings.updated} ${formatTime(at)}';
