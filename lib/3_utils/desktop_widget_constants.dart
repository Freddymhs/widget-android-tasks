/// Contrato entre el ejecutable de la vista y la extensión de GNOME que la
/// pinta (`gnome-extension/`).
class DesktopWidgetConstants {
  DesktopWidgetConstants._();

  /// Cambia si cambia la forma del JSON; `model.js` rechaza otro número.
  static const int schema = 1;

  // El widget no se desplaza: topes para que quepa en la pantalla.
  // «Con fecha» tiene dos: lo vencido no puede tapar lo de hoy.
  static const int maxOverdue = 5;
  static const int maxUpcoming = 8;
  static const int maxCases = 5;
  static const int maxLists = 8;

  // «Casos» y «Listas» ceden filas según lo que ocupe lo de arriba, medido
  // en líneas de texto a 1920x1200.
  static const int minCases = 2;
  static const int minLists = 3;
  static const int lineBudget = 40;
  static const int linesPerAlert = 3;
  static const int linesPerDetailedRow = 2;

  static const Duration retryInterval = Duration(minutes: 1);

  // ============== RUTAS ==============
  /// Junto a `vista.json`; trae TASKS_API_KEY y, si se quiere, TASKS_API_URL.
  static const String envFileName = 'task-hub.env';
  static const String apiKeyVar = 'TASKS_API_KEY';
  static const String apiUrlVar = 'TASKS_API_URL';
  static const String cacheHomeVar = 'XDG_CACHE_HOME';
  static const String cacheDirName = 'widget-android-tasks';
}

class BlockKind {
  BlockKind._();

  static const String alert = 'alert';
  static const String heading = 'heading';
  static const String note = 'note';
  static const String row = 'row';
  static const String more = 'more';
}
