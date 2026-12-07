import 'dart:convert';
import 'dart:io';

import '../daily_view_constants.dart';

/// Rutas locales y qué hacer con cada lista. Viven en un archivo fuera del
/// repositorio (ver `vista.example.json`).
class ViewConfig {
  final String casesDir;
  final String casesPrefix;
  final String presenteFile;
  final Set<String> hiddenLists;
  final List<String> summarizedLists;
  final Set<String> employmentLists;
  final List<String> homeLists;
  final Set<String> undecidedLists;
  final List<String> ideaLists;

  /// Opcionales: sin [routineFile] no hay tarjeta «Ahora».
  final String? routineFile;
  final String? modeFile;

  const ViewConfig({
    required this.casesDir,
    required this.casesPrefix,
    required this.presenteFile,
    this.hiddenLists = const {},
    this.summarizedLists = const [],
    this.employmentLists = const {},
    this.homeLists = const [],
    this.undecidedLists = const {},
    this.ideaLists = const [],
    this.routineFile,
    this.modeFile,
  });

  /// Lanza [FormatException] si el contenido no cumple el formato.
  factory ViewConfig.parse(String content, {required String home}) {
    final json = jsonDecode(content);
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Se esperaba un objeto JSON');
    }
    final prefix = json[DailyViewConstants.keyCasesPrefix] ?? '';
    if (prefix is! String) {
      throw const FormatException('Tipo inesperado en la configuración');
    }
    return ViewConfig(
      casesDir: _path(json, DailyViewConstants.keyCasesDir, home),
      casesPrefix: prefix,
      presenteFile: _path(json, DailyViewConstants.keyPresenteFile, home),
      hiddenLists: _names(json, DailyViewConstants.keyHiddenLists).toSet(),
      summarizedLists: _names(json, DailyViewConstants.keySummarizedLists),
      employmentLists:
          _names(json, DailyViewConstants.keyEmploymentLists).toSet(),
      homeLists: _names(json, DailyViewConstants.keyHomeLists),
      ideaLists: _names(json, DailyViewConstants.keyIdeaLists),
      undecidedLists:
          _names(json, DailyViewConstants.keyUndecidedLists).toSet(),
      routineFile: _optionalPath(json, DailyViewConstants.keyRoutineFile, home),
      modeFile: _optionalPath(json, DailyViewConstants.keyModeFile, home),
    );
  }

  static List<String> _names(Map<String, dynamic> json, String key) {
    final value = json[key] ?? <dynamic>[];
    if (value is! List) throw FormatException('"$key" debe ser una lista');
    return [for (final name in value) '$name'];
  }

  static String? _optionalPath(
    Map<String, dynamic> json,
    String key,
    String home,
  ) =>
      json[key] == null || json[key] == '' ? null : _path(json, key, home);

  static String _path(Map<String, dynamic> json, String key, String home) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Falta "$key"');
    }
    return value.startsWith('~/') ? '$home${value.substring(1)}' : value;
  }
}

/// Una variable vacía cuenta como no definida (regla de XDG).
String? envValue(Map<String, String> env, String name) {
  final value = env[name];
  return value == null || value.isEmpty ? null : value;
}

String viewConfigPath(Map<String, String> env) {
  final explicit = envValue(env, DailyViewConstants.configEnvVar);
  if (explicit != null) return explicit;
  final base = envValue(env, DailyViewConstants.xdgConfigEnvVar) ??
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
