import '../../1_domain/usecases/daily_view/build_daily_view.dart';
import '../../3_utils/daily_view_constants.dart';
import '../../3_utils/desktop_widget_constants.dart';
import 'daily_view_presenter.dart';

typedef _Block = Map<String, Object>;

/// Lo que la extensión pinta, de arriba abajo y sin decidir nada.
Map<String, Object> buildDesktopWidgetDocument(DailyView view, DateTime now) {
  final interval = view.alerts.isEmpty
      ? DailyViewConstants.refreshInterval
      : DesktopWidgetConstants.retryInterval;

  return {
    'schema': DesktopWidgetConstants.schema,
    'refreshSeconds': interval.inSeconds,
    'title': DailyViewStrings.title,
    'updated': updatedText(now),
    'blocks': [
      for (final alert in view.alerts)
        _text(BlockKind.alert, alertText(alert, now)),
      for (final section in viewSections(view, now)) ..._section(section),
    ],
  };
}

_Block _text(String kind, String text) => {'kind': kind, 'text': text};

List<_Block> _section(ViewSection section) {
  final title = section.title;
  final note = section.note;
  final blocks = [
    if (title != null)
      {
        ..._text(BlockKind.heading, title),
        if (section.newColumn) 'newColumn': true,
      },
    if (note != null) _text(BlockKind.note, note),
    for (final row in section.rows) _row(row),
  ];
  if (!section.startsFooter) return blocks;
  return [
    {...blocks.first, 'startsFooter': true},
    ...blocks.skip(1),
  ];
}

_Block _row(ViewRow row) {
  final side = row.side;
  return {
    ..._text(BlockKind.row, row.text),
    if (side != null) 'side': side,
    if (row.overdue) 'overdue': true,
    if (row.large) 'large': true,
    'lines': row.lines,
  };
}
