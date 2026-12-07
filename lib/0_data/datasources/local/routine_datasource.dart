import 'dart:convert';
import 'dart:io';

import '../../../1_domain/entities/routine_item.dart';
import '../../../3_utils/daily_view_constants.dart';
import '../../../3_utils/routine_constants.dart';

/// Lee el archivo de avisos. Lanza [FormatException] si no cumple el formato.
Future<List<RoutineItem>> readRoutine(String path) async {
  final content = await File(path)
      .readAsString()
      .timeout(DailyViewConstants.localReadTimeout);
  return parseRoutine(content);
}

List<RoutineItem> parseRoutine(String content) {
  final json = jsonDecode(content);
  if (json case {'items': final List<dynamic> items}) {
    return items.map(_item).toList();
  }
  throw const FormatException('Falta la lista "items"');
}

RoutineItem _item(dynamic json) {
  if (json
      case {
        'id': final String id,
        'tipo': final String kind,
        'accion': final String action,
        'cuando': final List<dynamic> slots,
      }) {
    final map = json as Map<String, dynamic>;
    return RoutineItem(
      id: id,
      kind: kind,
      action: action,
      command: _optional<String>(map, 'comando'),
      detail: _optional<String>(map, 'detalle'),
      isMark: map['marca'] == true,
      replaces: _list<String>(map, 'reemplaza'),
      slots: slots.map(_slot).toList(),
    );
  }
  throw FormatException('Item incompleto: $json');
}

RoutineSlot _slot(dynamic json) {
  if (json case {'hora': final String time}) {
    final map = json as Map<String, dynamic>;
    final match = RoutineConstants.timePattern.firstMatch(time);
    if (match == null) throw FormatException('Hora inválida: $time');
    return RoutineSlot(
      hour: int.parse(match.group(1)!),
      minute: int.parse(match.group(2)!),
      weekdays: _list<String>(map, 'dias').map(_weekday).toSet(),
      monthDays: _list<int>(map, 'diasDelMes'),
      evenWeekOnly: _evenWeekOnly(_optional<String>(map, 'semana')),
    );
  }
  throw FormatException('Horario sin "hora": $json');
}

/// Un tipo equivocado es un [FormatException]: un `as` lanzaría un error que
/// nadie atrapa y la tarjeta no diría qué archivo está mal.
T? _optional<T>(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value == null) return null;
  if (value is T) return value;
  throw FormatException('"$key" no sirve: $value');
}

Set<T> _list<T>(Map<String, dynamic> map, String key) {
  final values = _optional<List<dynamic>>(map, key) ?? const <dynamic>[];
  if (values.every((value) => value is T)) return values.cast<T>().toSet();
  throw FormatException('"$key" no sirve: $values');
}

bool? _evenWeekOnly(String? week) => switch (week) {
      null => null,
      RoutineConstants.evenWeek => true,
      RoutineConstants.oddWeek => false,
      _ => throw FormatException('Semana desconocida: $week'),
    };

int _weekday(String name) {
  final index = RoutineConstants.weekdays.indexOf(name);
  if (index < 0) throw FormatException('Día desconocido: $name');
  return index + DateTime.monday;
}
