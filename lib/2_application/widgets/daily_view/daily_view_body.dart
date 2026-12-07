import 'package:flutter/material.dart';

import '../../../1_domain/entities/daily_snapshot.dart';
import '../../../1_domain/usecases/daily_view/build_daily_view.dart';
import '../../../3_utils/app_constants.dart';
import '../../presenters/daily_view_presenter.dart';

const double _maxContentWidth = 900;
const int _clampLines = 2;

/// Las mismas partes que el widget, en una sola columna.
class DailyViewBody extends StatelessWidget {
  final DailyView view;
  final DateTime now;

  const DailyViewBody({super.key, required this.view, required this.now});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final alert in view.alerts) _AlertTile(alert, now),
              for (final section in viewSections(view, now))
                ..._section(section),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _section(ViewSection section) {
    final title = section.title;
    final note = section.note;
    final footer = section.footer;
    return [
      if (title != null) _SectionTitle(title),
      if (note != null) ListTile(dense: true, title: Text(note)),
      for (final row in section.rows) _RowTile(row),
      if (footer != null) ListTile(dense: true, title: Text(footer)),
    ];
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

class _RowTile extends StatelessWidget {
  final ViewRow row;

  const _RowTile(this.row);

  @override
  Widget build(BuildContext context) {
    final detail = row.detail;
    final side = row.side;
    return ListTile(
      dense: true,
      title: Text(
        row.text,
        maxLines: row.clamp ? _clampLines : null,
        overflow: row.clamp ? TextOverflow.ellipsis : null,
      ),
      subtitle: detail == null ? null : Text(detail),
      trailing: side == null
          ? null
          : Text(
              side,
              style: row.overdue
                  ? TextStyle(color: Theme.of(context).colorScheme.error)
                  : null,
            ),
    );
  }
}
