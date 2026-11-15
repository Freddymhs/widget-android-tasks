// APP CONSTANTS - Constantes globales de la aplicacion
// Centraliza todas las constantes para evitar magic numbers/strings

class AppConstants {
  AppConstants._();

  // ============== DURACIONES ==============
  static const Duration shortDuration = Duration(milliseconds: 300);
  static const Duration mediumDuration = Duration(milliseconds: 600);
  static const Duration longDuration = Duration(seconds: 1);
  static const Duration animationDuration = Duration(milliseconds: 250);

  // ============== PAGINACION ==============
  static const int pageSize = 20;
  static const int initialPage = 0;

  // ============== RETRY ==============
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  // ============== CACHE ==============
  static const Duration cacheExpiration = Duration(minutes: 5);
  static const String cacheKeyPrefix = 'cache_';

  // ============== UI ==============
  static const double defaultPadding = 16;
  static const double smallPadding = 8;
  static const double largePadding = 24;
  static const double defaultBorderRadius = 12;

  // ============== VALIDACION ==============
  static const int maxTitleLength = 100;

  // ============== WIDGET ANDROID ==============
  static const String tasksEndpoint =
      'https://tasks.fmarcos.dev/api/v1/tasks';
  static const String widgetName = 'TaskWidgetProvider';
  static const String widgetDataKey = 'tasks_data';

  // ============== WORKMANAGER ==============
  static const String workSyncTaskName = 'task_sync';
  static const String workSyncTaskId = 'taskSyncTask';

  // ============== HTTP ==============
  static const Duration httpTimeout = Duration(seconds: 10);
  static const String apiKeyHeader = 'x-api-key';
}

/// Strings de la aplicacion (preparado para internacionalizacion)
class AppStrings {
  AppStrings._();

  // ============== GENERAL ==============
  static const String appName = 'Flutter Starter';
  static const String loading = 'Cargando...';
  static const String error = 'Error';
  static const String retry = 'Reintentar';
  static const String cancel = 'Cancelar';
  static const String save = 'Guardar';
  static const String delete = 'Eliminar';
  static const String edit = 'Editar';
  static const String create = 'Crear';
  static const String search = 'Buscar';
  static const String noResults = 'Sin resultados';

  // ============== ERRORES ==============
  static const String genericError = 'Algo salio mal. Intenta de nuevo.';
  static const String networkError = 'Error de conexion. Verifica tu internet.';
  static const String serverError = 'Error del servidor. Intenta mas tarde.';
  static const String notFoundError = 'No encontrado.';

  // ============== EMPTY STATES ==============
  static const String emptyTasks = 'No hay tareas aun';
  static const String emptyTasksSubtitle = 'Crea tu primera tarea';
}
