import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'env_config.dart';

/// ============================================================
/// SUPABASE CONFIG - Inicializacion de Supabase
/// ============================================================
///
/// Uso:
/// 1. Configura SUPABASE_URL y SUPABASE_ANON_KEY en .env
/// 2. Llama await SupabaseConfig.init() en main.dart
/// 3. Accede al cliente: SupabaseConfig.client

class SupabaseConfig {
  SupabaseConfig._();

  static SupabaseClient? _client;

  /// Inicializa Supabase
  static Future<void> init() async {
    try {
      await Supabase.initialize(
        url: EnvConfig.supabaseUrl,
        anonKey: EnvConfig.supabaseAnonKey,
        debug: EnvConfig.debugMode,
      );
      _client = Supabase.instance.client;

      if (kDebugMode) {
        print('Supabase initialized successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Warning: Supabase initialization failed: $e');
        print('The app will work in offline/mock mode.');
      }
    }
  }

  /// Cliente de Supabase
  static SupabaseClient get client {
    if (_client == null) {
      throw Exception(
        'Supabase not initialized. Call SupabaseConfig.init() first.',
      );
    }
    return _client!;
  }

  /// Verifica si Supabase esta inicializado
  static bool get isInitialized => _client != null;

  /// Usuario actual autenticado (puede ser null)
  static User? get currentUser => _client?.auth.currentUser;

  /// Verifica si hay usuario autenticado
  static bool get isAuthenticated => currentUser != null;

  /// Sesion actual (puede ser null)
  static Session? get currentSession => _client?.auth.currentSession;
}
