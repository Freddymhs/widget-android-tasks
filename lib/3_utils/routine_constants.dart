/// Constantes de la tarjeta «Ahora»: lee el archivo de avisos y dice qué toca.
class RoutineConstants {
  RoutineConstants._();

  /// Cambia si cambia la forma del JSON; `model.js` rechaza otro número.
  static const int schema = 1;

  static const Duration maxRefresh = Duration(minutes: 1);

  /// Cuánto se sigue mostrando una marca (agua) después de su hora.
  static const Duration markWindow = Duration(minutes: 30);

  /// Filas de la rueda a cada lado de la actual.
  static const int neighbours = 2;

  /// Días mirados a cada lado: alcanza para llenar la rueda aun con pocos.
  static const int daysAround = 3;

  static const String workMode = 'laboral';
  static const Set<String> pausedInWorkMode = {'sprint', 'practica'};

  static const List<String> weekdays = [
    'lun',
    'mar',
    'mie',
    'jue',
    'vie',
    'sab',
    'dom',
  ];
  static const String evenWeek = 'par';
  static const String oddWeek = 'impar';

  /// `HH:MM`, de 00:00 a 23:59.
  static final RegExp timePattern = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');
}

class RoutineStrings {
  RoutineStrings._();

  static const String title = 'Ahora';
  static const String until = 'hasta las';
  static const String next = 'después';
  static const String unreadable = 'No se pudo leer';
}
