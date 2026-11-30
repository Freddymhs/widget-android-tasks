import '../../1_domain/entities/case_entity.dart';
import '../../1_domain/usecases/daily_view/build_daily_view.dart';
import '../../3_utils/daily_view_constants.dart';
import '../../3_utils/desktop_widget_constants.dart';
import '../widgets/daily_view/daily_view_format.dart';
import 'daily_view_presenter.dart';

typedef _Block = Map<String, Object>;

/// Lo que la extensión pinta, de arriba abajo y sin decidir nada.
Map<String, Object> buildDesktopWidgetDocument(DailyView view, DateTime now) {
  final interval = view.alerts.isEmpty
      ? DailyViewConstants.refreshInterval
      : DesktopWidgetConstants.retryInterval;
  final presente = _presente(view);
  final dated = _datedRows(view, now);
  final cases = view.cases?.map((item) => _case(item, now)).toList();
  final lists = _lists(view);

  // Lo de arriba manda: «Casos» y «Listas» se quedan con las líneas libres.
  final free = DesktopWidgetConstants.lineBudget -
      view.alerts.length * DesktopWidgetConstants.linesPerAlert -
      _lineCount(dated);
  final casesLimit = ((free - DesktopWidgetConstants.minLists) ~/
          DesktopWidgetConstants.linesPerDetailedRow)
      .clamp(
    DesktopWidgetConstants.minCases,
    DesktopWidgetConstants.maxCases,
  );
  final shownCases = _capped(cases ?? const [], casesLimit);
  final listsLimit = (free - _lineCount(shownCases)).clamp(
    DesktopWidgetConstants.minLists,
    DesktopWidgetConstants.maxLists,
  );

  return {
    'schema': DesktopWidgetConstants.schema,
    'refreshSeconds': interval.inSeconds,
    'title': DailyViewStrings.title,
    'updated': updatedText(now),
    'blocks': [
      for (final alert in view.alerts)
        _text(BlockKind.alert, alertText(alert, now)),
      ..._section(
        view,
        DailySection.presente,
        count: presente?.length,
        body: presente ?? const [],
      ),
      ..._section(
        view,
        DailySection.dated,
        count: view.dated.length,
        body: dated,
      ),
      ..._section(
        view,
        DailySection.cases,
        count: cases?.length,
        body: shownCases,
      ),
      ..._section(
        view,
        DailySection.lists,
        count: lists?.length,
        body: _capped(lists ?? const [], listsLimit),
      ),
      if (view.hiddenCount > 0)
        _text(BlockKind.note, hiddenListsText(view.hiddenCount)),
    ],
  };
}

_Block _text(String kind, String text) => {'kind': kind, 'text': text};

List<_Block> _section(
  DailyView view,
  DailySection section, {
  required int? count,
  required List<_Block> body,
}) {
  final note = sectionNote(view, section, count);
  return [
    _text(BlockKind.heading, section.title),
    if (note != null) _text(BlockKind.note, note),
    ...body,
  ];
}

/// Las primeras [limit] filas y, si sobran, cuántas.
List<_Block> _capped(
  List<_Block> rows,
  int limit, {
  String Function(int) more = _moreText,
}) {
  final left = rows.length - limit;
  return [
    ...rows.take(limit),
    if (left > 0) _text(BlockKind.more, more(left)),
  ];
}

String _moreText(int left) => '+$left ${DailyViewStrings.more}';

String _moreOverdueText(int left) {
  final words = left == 1
      ? DailyViewStrings.oneMoreOverdue
      : DailyViewStrings.moreOverdue;
  return '+$left $words';
}

int _lineCount(List<_Block> blocks) => blocks.fold(
      0,
      (total, block) =>
          total +
          (block.containsKey('detail')
              ? DesktopWidgetConstants.linesPerDetailedRow
              : 1),
    );

/// Vencidas y, debajo, hoy y próximas: cada grupo con su tope.
List<_Block> _datedRows(DailyView view, DateTime now) => [
      ..._capped(
        [
          for (final item in view.dated)
            if (item.overdue) _dated(item, now),
        ],
        DesktopWidgetConstants.maxOverdue,
        more: _moreOverdueText,
      ),
      ..._capped(
        [
          for (final item in view.dated)
            if (!item.overdue) _dated(item, now),
        ],
        DesktopWidgetConstants.maxUpcoming,
      ),
    ];

List<_Block>? _presente(DailyView view) => view.presente
    ?.map((line) => {..._text(BlockKind.row, line), 'wrap': true})
    .toList();

_Block _dated(DatedItem item, DateTime now) => {
      ..._text(BlockKind.row, item.title),
      'detail': item.origin,
      'side': datedDay(item, now),
      if (item.overdue) 'overdue': true,
    };

_Block _case(CaseEntity item, DateTime now) {
  final date = item.nextStepDate;
  return {
    ..._text(BlockKind.row, item.name),
    'detail': item.nextStep ?? DailyViewStrings.noNextStep,
    if (date != null) 'side': formatDay(date, now),
  };
}

List<_Block>? _lists(DailyView view) => view.lists
    ?.map(
      (group) => {
        ..._text(BlockKind.row, group.label),
        'side': '${group.tasks.length}',
      },
    )
    .toList();
