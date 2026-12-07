import '../../../3_utils/routine_constants.dart';
import '../../entities/routine_item.dart';

class RoutineEntry {
  final RoutineItem item;
  final bool rare;

  const RoutineEntry(this.item, {required this.rare});
}

/// Lo que empieza a una hora y dura hasta el bloque siguiente.
class RoutineBlock {
  final DateTime start;
  final List<RoutineEntry> entries;

  const RoutineBlock(this.start, this.entries);
}

class RoutineNow {
  /// Bloques vecinos con su distancia al actual (0).
  final Map<int, RoutineBlock> wheel;
  final List<RoutineItem> marks;
  final DateTime? nextChange;

  const RoutineNow({
    required this.wheel,
    required this.marks,
    required this.nextChange,
  });

  RoutineBlock? get current => wheel[0];
  RoutineBlock? get next => wheel[1];
}

RoutineNow buildRoutineNow(
  List<RoutineItem> items,
  DateTime now, {
  String? mode,
}) {
  final visible = items.where((item) => !_paused(item, mode)).toList();
  final blocks = <RoutineBlock>[];
  final marks = <RoutineItem>[];
  const around = RoutineConstants.daysAround;

  for (var offset = -around; offset <= around; offset++) {
    final day = DateTime(now.year, now.month, now.day + offset);
    final starts = _startsOn(visible, day);
    for (final time in starts.keys.toList()..sort()) {
      final entries = starts[time]!;
      marks.addAll(
        entries
            .where((e) => e.item.isMark && _isMarking(time, now))
            .map((e) => e.item),
      );
      final opening = entries.where((e) => !e.item.isMark).toList();
      if (opening.isNotEmpty) blocks.add(RoutineBlock(time, opening));
    }
  }

  final index = blocks.lastIndexWhere((block) => !block.start.isAfter(now));
  const reach = RoutineConstants.neighbours;
  final wheel = {
    for (var offset = -reach; offset <= reach; offset++)
      if (index >= 0 && index + offset >= 0 && index + offset < blocks.length)
        offset: blocks[index + offset],
  };
  return RoutineNow(
    wheel: wheel,
    marks: marks,
    nextChange: wheel[1]?.start,
  );
}

bool _paused(RoutineItem item, String? mode) =>
    mode == RoutineConstants.workMode &&
    RoutineConstants.pausedInWorkMode.contains(item.kind);

bool _isMarking(DateTime start, DateTime now) =>
    !start.isAfter(now) &&
    now.difference(start) < RoutineConstants.markWindow;

/// Lo del día agrupado por hora, ya sin lo que otro item reemplaza.
Map<DateTime, List<RoutineEntry>> _startsOn(
  List<RoutineItem> items,
  DateTime day,
) {
  final today = [
    for (final item in items)
      for (final slot in item.slots)
        if (_fallsOn(slot, day)) (item: item, slot: slot),
  ];
  final replaced = {for (final one in today) ...one.item.replaces};

  final starts = <DateTime, List<RoutineEntry>>{};
  for (final (:item, :slot) in today) {
    if (replaced.contains(item.id)) continue;
    final time =
        DateTime(day.year, day.month, day.day, slot.hour, slot.minute);
    starts.putIfAbsent(time, () => []).add(
          RoutineEntry(item, rare: slot.isRare),
        );
  }
  return starts;
}

bool _fallsOn(RoutineSlot slot, DateTime day) {
  if (slot.weekdays.isNotEmpty && !slot.weekdays.contains(day.weekday)) {
    return false;
  }
  if (slot.monthDays.isNotEmpty && !slot.monthDays.contains(day.day)) {
    return false;
  }
  final even = slot.evenWeekOnly;
  return even == null || _isoWeek(day).isEven == even;
}

/// Semana ISO 8601: la del jueves de esa semana.
int _isoWeek(DateTime day) {
  final thursday = DateTime.utc(
    day.year,
    day.month,
    day.day + DateTime.thursday - day.weekday,
  );
  final firstDay = DateTime.utc(thursday.year);
  return thursday.difference(firstDay).inDays ~/ DateTime.daysPerWeek + 1;
}
