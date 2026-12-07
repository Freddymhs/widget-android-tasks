/// Contrato entre el ejecutable de la vista y la extensión de GNOME que la
/// pinta (`gnome-extension/`).
class DesktopWidgetConstants {
  DesktopWidgetConstants._();

  /// Cambia si cambia la forma del JSON; `model.js` rechaza otro número.
  static const int schema = 1;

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
}
