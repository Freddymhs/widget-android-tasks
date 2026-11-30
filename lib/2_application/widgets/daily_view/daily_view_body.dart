import 'package:flutter/material.dart';

import '../../../1_domain/entities/daily_snapshot.dart';
import '../../../1_domain/usecases/daily_view/build_daily_view.dart';
import '../../../3_utils/app_constants.dart';
import '../../../3_utils/daily_view_constants.dart';
import '../../presenters/daily_view_presenter.dart';
import 'daily_view_format.dart';

const double _maxContentWidth = 900;

class DailyViewBody extends StatelessWidget {
  final DailyView view;
  final DateTime now;

  const DailyViewBody({super.key, required this.view, required this.now});

  List<Widget> _section(DailySection section, List<Widget>? children) {
    final note = sectionNote(view, section, children?.length);
    return [
      _SectionTitle(section.title),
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
                DailySection.presente,
                view.presente
                    ?.map((line) => ListTile(dense: true, title: Text(line)))
                    .toList(),
              ),
              ..._section(
                DailySection.dated,
                [for (final item in view.dated) _DatedTile(item, now)],
              ),
              ..._section(
                DailySection.cases,
                view.cases?.map((item) {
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
                DailySection.lists,
                lists == null
                    ? null
                    : [for (final group in lists) _GroupTile(group, now)],
              ),
              if (view.hiddenCount > 0)
                ListTile(
                  dense: true,
                  title: Text(hiddenListsText(view.hiddenCount)),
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
    return Card(
      color: colors.errorContainer,
      child: ListTile(
        dense: true,
        leading: Icon(Icons.warning_amber, color: colors.onErrorContainer),
        title: Text(
          alertText(alert, now),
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
    return ListTile(
      dense: true,
      title: Text(item.title),
      subtitle: Text(item.origin),
      trailing: Text(
        datedDay(item, now),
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
