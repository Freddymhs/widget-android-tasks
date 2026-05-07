import 'package:intl/intl.dart';

/// ============================================================
/// DATETIME EXTENSIONS - Extensiones utiles para DateTime
/// ============================================================

extension DateTimeExtensions on DateTime {
  /// Formato: dd-MM-yyyy HH:mm:ss
  String toFormattedString() {
    return DateFormat('dd-MM-yyyy HH:mm:ss').format(this);
  }

  /// Formato localizado: dd de MMMM de yyyy
  String toLocalizedString({String locale = 'es_ES'}) {
    return DateFormat("dd 'de' MMMM 'de' yyyy", locale).format(this);
  }

  /// Formato: HH:mm
  String toTimeString() {
    return DateFormat('HH:mm').format(this);
  }

  /// Formato: dd/MM/yyyy
  String toShortDateString() {
    return DateFormat('dd/MM/yyyy').format(this);
  }

  /// Formato ISO 8601
  String toIsoString() {
    return toIso8601String();
  }

  /// Verifica si es hoy
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Verifica si es ayer
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  /// Verifica si es manana
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  /// Calcula dias entre dos fechas
  int daysBetween(DateTime other) {
    return difference(other).inDays.abs();
  }

  /// Verifica si esta en el pasado
  bool get isPast => isBefore(DateTime.now());

  /// Verifica si esta en el futuro
  bool get isFuture => isAfter(DateTime.now());

  /// Obtiene el inicio del dia (00:00:00)
  DateTime get startOfDay => DateTime(year, month, day);

  /// Obtiene el fin del dia (23:59:59)
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59);

  /// Formato relativo: "Hoy", "Ayer", o fecha
  String toRelativeString() {
    if (isToday) return 'Hoy';
    if (isYesterday) return 'Ayer';
    if (isTomorrow) return 'Manana';
    return toShortDateString();
  }
}
