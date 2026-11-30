import 'dart:convert';
import 'dart:io';

import '../daily_view_constants.dart';

/// Rutas locales y listas ocultas. Viven en un archivo fuera del repositorio
/// (ver `vista.example.json`).
class ViewConfig {
  final String casesDir;
  final String casesPrefix;
  final String presenteFile;
  final Set<String> hiddenLists;

  const ViewConfig({
    required this.casesDir,
    required this.casesPrefix,
    required this.presenteFile,
    this.hiddenLists = const {},
  });

  /// Lanza [FormatException] si el contenido no cumple el formato.
  factory ViewConfig.parse(String content, {required String home}) {
    final json = jsonDecode(content);
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Se esperaba un objeto JSON');
    }
    final prefix = json[DailyViewConstants.keyCasesPrefix] ?? '';
    final hidden = json[DailyViewConstants.keyHiddenLists] ?? <dynamic>[];
    if (prefix is! String || hidden is! List) {
      throw const FormatException('Tipo inesperado en la configuración');
    }
    return ViewConfig(
      casesDir: _path(json, DailyViewConstants.keyCasesDir, home),
      casesPrefix: prefix,
      presenteFile: _path(json, DailyViewConstants.keyPresenteFile, home),
      hiddenLists: hidden.map((e) => '$e').toSet(),
    );
  }

  static String _path(Map<String, dynamic> json, String key, String home) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Falta "$key"');
    }
    return value.startsWith('~/') ? '$home${value.substring(1)}' : value;
  }
}

/// Una variable vacía cuenta como no definida (regla de XDG).
String? _envValue(Map<String, String> env, String name) {
  final value = env[name];
  return value == null || value.isEmpty ? null : value;
}

String viewConfigPath(Map<String, String> env) {
  final explicit = _envValue(env, DailyViewConstants.configEnvVar);
  if (explicit != null) return explicit;
  final base = _envValue(env, DailyViewConstants.xdgConfigEnvVar) ??
      '${env[DailyViewConstants.homeEnvVar]}/.config';
  return '$base/${DailyViewConstants.configRelativePath}';
}

Future<ViewConfig> loadViewConfig(Map<String, String> env) async {
  final content = await File(viewConfigPath(env)).readAsString();
  return ViewConfig.parse(
    content,
    home: env[DailyViewConstants.homeEnvVar] ?? '',
  );
}
