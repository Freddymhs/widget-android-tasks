import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// ============================================================
/// ENV CONFIG - Configuracion de variables de entorno
/// ============================================================
///
/// Uso:
/// 1. Crea un archivo .env en la raiz del proyecto
/// 2. Llama await EnvConfig.init() en main.dart
/// 3. Accede a las variables: EnvConfig.supabaseUrl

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

  // ============== SUPABASE ==============

  /// URL de Supabase
  static String get supabaseUrl =>
      dotenv.env['SUPABASE_URL'] ?? 'https://your-project.supabase.co';

  /// Anon Key de Supabase
  static String get supabaseAnonKey =>
      dotenv.env['SUPABASE_ANON_KEY'] ?? 'your-anon-key';

  // ============== APP CONFIG ==============

  /// Nombre de la app
  static String get appName =>
      dotenv.env['APP_NAME'] ?? 'FlutterStarterCleanArch';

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
