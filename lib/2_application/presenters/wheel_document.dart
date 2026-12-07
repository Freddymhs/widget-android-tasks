import '../../1_domain/usecases/routine/build_routine_now.dart';
import '../../3_utils/routine_constants.dart';

/// Lo que la tarjeta «Ahora» pinta, sin decidir nada.
Map<String, Object> buildWheelDocument(RoutineNow view, DateTime now) {
  final current = view.current;
  final next = view.next;

  return {
    'schema': RoutineConstants.schema,
    'refreshSeconds': _refreshSeconds(view.nextChange, now),
    'title': RoutineStrings.title,
    'wheel': [
      for (final MapEntry(:key, :value) in view.wheel.entries)
        {'offset': key, 'time': _time(value.start)},
    ],
    if (current != null)
      'current': {
        'time': _time(current.start),
        if (next != null) 'until': _time(next.start),
        if (next != null)
          'untilText': '${RoutineStrings.until} ${_time(next.start)}',
        'entries': [
          for (final entry in current.entries)
            {
              'action': entry.item.action,
              if (entry.item.command != null) 'command': entry.item.command!,
              if (entry.item.detail != null) 'detail': entry.item.detail!,
              'rare': entry.rare,
            },
        ],
      },
    if (next != null)
      'next': {
        'text': next.entries.map((e) => e.item.action).join(' · '),
        'label': RoutineStrings.next,
      },
    'marks': [for (final mark in view.marks) mark.action],
  };
}

/// Relee justo al cambiar el bloque, y como mucho en un minuto para tomar las
/// ediciones del archivo.
int _refreshSeconds(DateTime? nextChange, DateTime now) {
  final max = RoutineConstants.maxRefresh.inSeconds;
  if (nextChange == null) return max;
  final seconds = nextChange.difference(now).inSeconds;
  return seconds.clamp(1, max);
}

String _time(DateTime date) =>
    '${'${date.hour}'.padLeft(2, '0')}:${'${date.minute}'.padLeft(2, '0')}';
