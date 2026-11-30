/// Constantes de la vista diaria de escritorio.
class DailyViewConstants {
  DailyViewConstants._();

  static const int horizonDays = 7;
  static const int presenteLimit = 5;
  static const Duration refreshInterval = Duration(minutes: 5);
  static const Duration localReadTimeout = Duration(seconds: 8);

  // ============== CONFIGURACION ==============
  static const String configEnvVar = 'VISTA_CONFIG';
  static const String xdgConfigEnvVar = 'XDG_CONFIG_HOME';
  static const String homeEnvVar = 'HOME';
  static const String configRelativePath = 'widget-android-tasks/vista.json';
  static const String keyCasesDir = 'casosDir';
  static const String keyCasesPrefix = 'casosPrefijo';
  static const String keyPresenteFile = 'presenteArchivo';
  static const String keyHiddenLists = 'listasOcultas';

  // ============== FUENTES ==============
  static const String caseFileName = 'LEEME.md';
  static const String sectionSeparator = ' / ';
  static const String originSeparator = ' · ';
  static const String cacheKeyPrefix = 'daily_view_';
}

class DailyViewStrings {
  DailyViewStrings._();

  static const String title = 'Vista diaria';
  static const String presente = 'Presente';
  static const String dated = 'Con fecha';
  static const String cases = 'Casos';
  static const String lists = 'Listas';

  static const String noData = 'Sin datos: la fuente no respondió';
  static const String incomplete = 'Incompleto: falta una fuente';
  static const String noPresente = 'Nada marcado #presente';
  static const String noDated = 'Nada vencido ni en los próximos '
      '${DailyViewConstants.horizonDays} días';
  static const String noCases = 'Sin casos';
  static const String noLists = 'Sin tareas en listas';
  static const String noNextStep = 'sin próximo paso';
  static const String noList = 'Sin lista';
  static const String hiddenLists = 'Listas ocultas por configuración';
  static const String caseOrigin = 'Caso';
  static const String today = 'hoy';
  static const String overdue = 'vencido';
  static const String updated = 'Actualizado';
  static const String lastData = 'Último dato';
  static const String neverData = 'Sin dato anterior';
  static const String refresh = 'Actualizar';
  static const String buildFailed = 'No se pudo armar la vista';
  static const String more = 'más';
  static const String oneMoreOverdue = 'vencida más';
  static const String moreOverdue = 'vencidas más';

  static const String noResponse = 'no responde';
  static const String originEmpty =
      'task-hub no entregó ninguna tarea (no informa si falló)';
  static const String casesUnreadable = 'no se pudo leer la carpeta';
  static const String presenteUnreadable = 'no se pudo leer el archivo';
  static const String configUnreadable = 'no se pudo leer';
}
