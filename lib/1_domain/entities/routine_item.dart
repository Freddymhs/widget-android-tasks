/// Cuándo ocurre un item. Sin `weekdays` ni `monthDays`, todos los días.
class RoutineSlot {
  final int hour;
  final int minute;

  /// 1 = lunes, como `DateTime.weekday`.
  final Set<int> weekdays;
  final Set<int> monthDays;
  final bool? evenWeekOnly;

  const RoutineSlot({
    required this.hour,
    required this.minute,
    this.weekdays = const {},
    this.monthDays = const {},
    this.evenWeekOnly,
  });

  /// No cae todas las semanas: se destaca para que no se olvide.
  bool get isRare => monthDays.isNotEmpty || evenWeekOnly != null;
}

class RoutineItem {
  final String id;
  final String kind;
  final String action;
  final String? command;
  final String? detail;

  /// Recordatorio corto que no abre un bloque (agua).
  final bool isMark;
  final Set<String> replaces;
  final List<RoutineSlot> slots;

  const RoutineItem({
    required this.id,
    required this.kind,
    required this.action,
    required this.slots,
    this.command,
    this.detail,
    this.isMark = false,
    this.replaces = const {},
  });
}
