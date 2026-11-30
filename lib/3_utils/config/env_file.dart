import 'dart:convert';

const _comment = '#';
const _assign = '=';
const _quotes = ['"', "'"];

/// Formato `.env`, sin Flutter. Una línea `CLAVE=valor` por entrada.
Map<String, String> parseEnvFile(String content) {
  final values = <String, String>{};
  for (final raw in const LineSplitter().convert(content)) {
    final line = raw.trim();
    final split = line.indexOf(_assign);
    if (line.startsWith(_comment) || split < 0) continue;
    final key = line.substring(0, split).trim();
    values[key] = _unquote(line.substring(split + 1).trim());
  }
  return values;
}

String _unquote(String value) {
  final quoted = value.length > 1 &&
      _quotes.any((q) => value.startsWith(q) && value.endsWith(q));
  return quoted ? value.substring(1, value.length - 1) : value;
}
