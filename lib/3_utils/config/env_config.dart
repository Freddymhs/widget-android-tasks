import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// ============================================================
/// ENV CONFIG - Configuracion de variables de entorno
/// ============================================================
///
/// Uso:
/// 1. Crea un archivo .env en la raiz del proyecto
/// 2. Llama await EnvConfig.init() en main.dart
/// 3. Accede a las variables: EnvConfig.tasksApiUrl

class EnvConfig {
  EnvConfig._();

  /// Inicializa las variables de entorno
  static Future<void> init() async {
    try {
      await dotenv.load();
    } catch (e) {
      if (kDebugMode) {
        print('Warning: .env file not found. Using default values.');
      }
    }
  }

  // ============== TASKS API ==============

  /// URL del endpoint de tareas
  static String get tasksApiUrl =>
      dotenv.env['TASKS_API_URL'] ?? 'https://tasks.fmarcos.dev/api/v1/tasks';

  /// API key de task-hub (header x-api-key). Sin ella la API responde 401.
  static String get tasksApiKey => dotenv.env['TASKS_API_KEY'] ?? '';

  // ============== APP CONFIG ==============

  /// Nombre de la app
  static String get appName =>
      dotenv.env['APP_NAME'] ?? 'widget_android_tasks';

  /// Ambiente actual (development, staging, production)
  static String get appEnv => dotenv.env['APP_ENV'] ?? 'development';

  /// Modo debug
  static bool get debugMode =>
      dotenv.env['DEBUG_MODE']?.toLowerCase() == 'true' || kDebugMode;

  // ============== HELPERS ==============

  /// Verifica si esta en produccion
  static bool get isProduction => appEnv == 'production';

  /// Verifica si esta en desarrollo
  static bool get isDevelopment => appEnv == 'development';

  /// Verifica si esta en staging
  static bool get isStaging => appEnv == 'staging';
}
