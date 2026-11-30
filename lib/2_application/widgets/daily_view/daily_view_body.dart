import 'package:flutter/material.dart';

import '../../../1_domain/entities/daily_snapshot.dart';
import '../../../1_domain/usecases/daily_view/build_daily_view.dart';
import '../../../3_utils/app_constants.dart';
import '../../../3_utils/daily_view_constants.dart';
import 'daily_view_format.dart';

const double _maxContentWidth = 900;

const Set<SourceId> _taskSources = {
  SourceId.taskHub,
  SourceId.todoist,
  SourceId.reminders,
};

class DailyViewBody extends StatelessWidget {
  final DailyView view;
  final DateTime now;

  const DailyViewBody({super.key, required this.view, required this.now});

  bool _affected(Set<SourceId> sources) =>
      view.alerts.any((a) => sources.contains(a.source));

  /// Una parte vacía solo dice "no hay" si sus fuentes respondieron.
  List<Widget> _section({
    required String title,
    required List<Widget>? children,
    required Set<SourceId> sources,
    required String emptyText,
  }) {
    final String? note;
    if (children == null) {
      note = DailyViewStrings.noData;
    } else if (children.isNotEmpty) {
      note = null;
    } else {
      note = _affected(sources) ? DailyViewStrings.incomplete : emptyText;
    }
    return [
      _SectionTitle(title),
      if (note != null) ListTile(dense: true, title: Text(note)),
      ...?children,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final lists = view.lists;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final alert in view.alerts) _AlertTile(alert, now),
              ..._section(
                title: DailyViewStrings.presente,
                sources: {SourceId.presente},
                emptyText: DailyViewStrings.noPresente,
                children: view.presente
                    ?.map((line) => ListTile(dense: true, title: Text(line)))
                    .toList(),
              ),
              ..._section(
                title: DailyViewStrings.dated,
                sources: {..._taskSources, SourceId.cases},
                emptyText: DailyViewStrings.noDated,
                children: [
                  for (final item in view.dated) _DatedTile(item, now),
                ],
              ),
              ..._section(
                title: DailyViewStrings.cases,
                sources: {SourceId.cases},
                emptyText: DailyViewStrings.noCases,
                children: view.cases?.map((item) {
                  final date = item.nextStepDate;
                  return ListTile(
                    dense: true,
                    title: Text(item.name),
                    subtitle:
                        Text(item.nextStep ?? DailyViewStrings.noNextStep),
                    trailing: date == null ? null : Text(formatDay(date, now)),
                  );
                }).toList(),
              ),
              ..._section(
                title: DailyViewStrings.lists,
                sources: _taskSources,
                emptyText: DailyViewStrings.noLists,
                children: lists == null
                    ? null
                    : [for (final group in lists) _GroupTile(group, now)],
              ),
              if (view.hiddenCount > 0)
                ListTile(
                  dense: true,
                  title: Text(
                    '${DailyViewStrings.hiddenLists}: ${view.hiddenCount}',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppConstants.largePadding),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _AlertTile extends StatelessWidget {
  final SourceAlert alert;
  final DateTime now;

  const _AlertTile(this.alert, this.now);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final at = alert.lastDataAt;
    // La configuración no es un dato con hora.
    final String suffix;
    if (alert.source == SourceId.config) {
      suffix = '';
    } else if (at == null) {
      suffix = '. ${DailyViewStrings.neverData}';
    } else {
      suffix = '. ${DailyViewStrings.lastData}: ${formatMoment(at, now)}';
    }
    return Card(
      color: colors.errorContainer,
      child: ListTile(
        dense: true,
        leading: Icon(Icons.warning_amber, color: colors.onErrorContainer),
        title: Text(
          '${alert.source.label}: ${alert.problem}$suffix',
          style: TextStyle(color: colors.onErrorContainer),
        ),
      ),
    );
  }
}

class _DatedTile extends StatelessWidget {
  final DatedItem item;
  final DateTime now;

  const _DatedTile(this.item, this.now);

  @override
  Widget build(BuildContext context) {
    final day = formatDay(item.day, now);
    return ListTile(
      dense: true,
      title: Text(item.title),
      subtitle: Text(item.origin),
      trailing: Text(
        item.overdue ? '${DailyViewStrings.overdue} $day' : day,
        style: item.overdue
            ? TextStyle(color: Theme.of(context).colorScheme.error)
            : null,
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  final ListGroup group;
  final DateTime now;

  const _GroupTile(this.group, this.now);

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      key: PageStorageKey(group.label),
      title: Text('${group.label} (${group.tasks.length})'),
      children: [
        for (final task in group.tasks)
          ListTile(
            dense: true,
            title: Text(task.title),
            trailing: task.dueDate == null
                ? null
                : Text(formatDay(task.dueDate!, now)),
          ),
      ],
    );
  }
}
