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
  static const String keyEmploymentLists = 'listasEmpleo';
  static const String keyHomeLists = 'listasCasa';
  static const String keyIdeaLists = 'listasIdeas';
  static const String keySummarizedLists = 'listasResumidas';
  static const String keyUndecidedLists = 'listasPorDecidir';
  static const String keyRoutineFile = 'avisosArchivo';
  static const String keyModeFile = 'modoArchivo';

  // ============== FUENTES ==============
  static const String caseFileName = 'LEEME.md';
  static const String sectionSeparator = ' / ';
  static const String originSeparator = ' · ';
  static const String cacheKeyPrefix = 'daily_view_';

  // ============== TEXTO ==============
  /// Arranques que no dicen nada. «que» pegado solo ante un infinitivo.
  static const String fillerStart = r'^\s*(?:te\w{0,2}go\s+(?:que|qe)'
      r'(?:\s+|(?=\p{L}+r(?!\p{L})))'
      r'|me\s+falta\s+|creo\s+que\s+|hay\s+que\s+'
      r'|necesito\s+|quiero\s+|debo\s+)';
}

class DailyViewStrings {
  DailyViewStrings._();

  static const String title = 'Vista diaria';
  static const String presente = 'Presente';
  static const String today = 'hoy';
  static const String todayGroup = 'HOY';
  static const String employment = 'EMPLEO';
  static const String home = 'CASA Y COMPRAS';
  static const String ideas = 'IDEAS';

  static String undecided(int count) => 'POR DECIDIR ($count)';
  static String later(int count) =>
      'DESPUÉS: $count ${count == 1 ? 'guardada' : 'guardadas'}';
  static String daysLeft(int days) => days == 1 ? 'en 1 día' : 'en $days días';

  static const String noData = 'Sin datos: la fuente no respondió';
  static const String incomplete = 'Incompleto: falta una fuente';
  static const String noPresente = 'Nada marcado #presente';
  static const String noToday = 'Nada con fecha ni urgente';
  static const String noCases = 'Sin casos';
  static const String noNextStep = 'sin próximo paso';
  static const String noList = 'Sin lista';
  static const String overdue = 'vencido';
  static const String updated = 'Actualizado';
  static const String lastData = 'Último dato';
  static const String neverData = 'Sin dato anterior';
  static const String refresh = 'Actualizar';
  static const String buildFailed = 'No se pudo armar la vista';

  static const String noResponse = 'no responde';
  static const String originEmpty =
      'task-hub no entregó ninguna tarea (no informa si falló)';
  static const String casesUnreadable = 'no se pudo leer la carpeta';
  static const String presenteUnreadable = 'no se pudo leer el archivo';
  static const String configUnreadable = 'no se pudo leer';
}
