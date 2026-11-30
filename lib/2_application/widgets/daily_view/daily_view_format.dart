import 'package:intl/intl.dart';

import '../../../3_utils/daily_view_constants.dart';

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String formatTime(DateTime time) => DateFormat('HH:mm').format(time);

String formatDay(DateTime day, DateTime now) => _sameDay(day, now)
    ? DailyViewStrings.today
    : DateFormat('dd/MM').format(day);

/// Con día si el dato no es de hoy.
String formatMoment(DateTime moment, DateTime now) => _sameDay(moment, now)
    ? formatTime(moment)
    : '${formatDay(moment, now)} ${formatTime(moment)}';
