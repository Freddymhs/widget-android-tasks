import 'dart:io';

import '../../../1_domain/entities/case_entity.dart';
import '../../../3_utils/daily_view_constants.dart';

final _title = RegExp('^# ', multiLine: true);
final _nextStep = RegExp(
  r'^\*\*Próximo paso \((\d{4}-\d{2}-\d{2})\):\*\*[ \t]*(\S.*?)[ \t\r]*$',
  multiLine: true,
);

CaseEntity parseCase(String name, String content) {
  final title = _title.firstMatch(content);
  final match =
      title == null ? null : _nextStep.firstMatch(content.substring(title.end));
  final date = match == null ? null : _strictDate(match.group(1)!);
  if (date == null) return CaseEntity(name: name);
  return CaseEntity(name: name, nextStep: match!.group(2), nextStepDate: date);
}

/// `DateTime.parse` acepta 2030-13-40 y lo corre de mes; aquí no.
DateTime? _strictDate(String text) {
  final date = DateTime.tryParse(text);
  if (date == null || !date.toIso8601String().startsWith(text)) return null;
  return date;
}

/// Lee carpetas de caso. Solo lectura.
class CaseFoldersDataSource {
  /// Lanza [FileSystemException] si la carpeta base no se puede leer.
  Future<List<CaseEntity>> read({
    required String dir,
    required String prefix,
  }) async {
    final cases = <CaseEntity>[];
    await for (final entry in Directory(dir).list()) {
      final folder = entry.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      if (entry is! Directory || !folder.startsWith(prefix)) continue;
      final file = File('${entry.path}/${DailyViewConstants.caseFileName}');
      if (!file.existsSync()) continue;
      final name = folder.substring(prefix.length);
      cases.add(parseCase(name, await file.readAsString()));
    }
    return cases..sort((a, b) => a.name.compareTo(b.name));
  }
}
