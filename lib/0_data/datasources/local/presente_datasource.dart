import 'dart:convert';
import 'dart:io';

import '../../../3_utils/daily_view_constants.dart';

const _frontmatterFence = '---';
const _bullet = '- ';

/// Las viñetas del archivo, sin su frontmatter.
List<String> parsePresente(String content) {
  final lines = const LineSplitter().convert(content);
  bool isFence(String line) => line.trim() == _frontmatterFence;
  final hasFrontmatter = lines.isNotEmpty && isFence(lines.first);
  final bodyStart = hasFrontmatter ? lines.indexWhere(isFence, 1) + 1 : 0;
  return lines
      .skip(bodyStart)
      .where((line) => line.startsWith(_bullet))
      .map((line) => line.substring(_bullet.length).trim())
      .take(DailyViewConstants.presenteLimit)
      .toList();
}

/// Solo lectura.
class PresenteDataSource {
  /// Lanza [FileSystemException] si el archivo no se puede leer.
  Future<List<String>> read(String path) async =>
      parsePresente(await File(path).readAsString());
}
