import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:widget_android_tasks/0_data/datasources/local/case_folders_datasource.dart';
import 'package:widget_android_tasks/0_data/datasources/local/presente_datasource.dart';

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('vista_test_'));
  tearDown(() => root.deleteSync(recursive: true));

  void writeCase(String folder, String leeme) {
    Directory('${root.path}/$folder').createSync();
    File('${root.path}/$folder/LEEME.md').writeAsStringSync(leeme);
  }

  group('parseCase', () {
    test('toma fecha y texto de la línea bajo el título', () {
      final parsed = parseCase(
        'a',
        '# Titulo\n\n**Próximo paso (2030-02-01):** llamar al taller\n',
      );

      expect(parsed.nextStepDate, DateTime(2030, 2));
      expect(parsed.nextStep, 'llamar al taller');
    });

    for (final (label, content) in [
      ('sin la línea', '# Titulo\ntexto'),
      ('línea sobre el título', '**Próximo paso (2030-02-01):** x\n# T'),
      ('fecha imposible', '# T\n**Próximo paso (2030-13-40):** x'),
      ('sin fecha', '# T\n**Próximo paso:** x'),
      ('sin texto', '# T\n**Próximo paso (2030-02-01):**   '),
    ]) {
      test('$label: sin próximo paso', () {
        final parsed = parseCase('a', content);

        expect(parsed.nextStep, isNull);
        expect(parsed.nextStepDate, isNull);
      });
    }
  });

  group('CaseFoldersDataSource', () {
    test('solo carpetas con el prefijo y con LEEME.md', () async {
      writeCase('caso-b', '# B');
      writeCase('caso-a', '# A\n**Próximo paso (2030-02-01):** paso');
      writeCase('otra', '# O');
      Directory('${root.path}/caso-sin-leeme').createSync();

      final cases =
          await CaseFoldersDataSource().read(dir: root.path, prefix: 'caso-');

      expect(cases.map((c) => c.name), ['a', 'b']);
    });

    test('carpeta base inexistente falla, no devuelve vacío', () {
      expect(
        CaseFoldersDataSource().read(dir: '${root.path}/no-existe', prefix: ''),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('no modifica nada de lo que lee', () async {
      writeCase('caso-a', '# A');
      File('${root.path}/presente.md').writeAsStringSync('- uno\n');
      String snapshot() => (root.listSync(recursive: true)
            ..sort((a, b) => a.path.compareTo(b.path)))
          .map(
            (e) => '${e.path} ${e.statSync().modified} '
                '${e is File ? e.readAsStringSync() : ''}',
          )
          .join('\n');
      final before = snapshot();

      await CaseFoldersDataSource().read(dir: root.path, prefix: 'caso-');
      await PresenteDataSource().read('${root.path}/presente.md');

      expect(snapshot(), before);
    });
  });

  group('presente', () {
    test('devuelve las viñetas, sin frontmatter ni explicación, tope 5', () {
      final lines = parsePresente(
        '---\ntipo: vista\nlista:\n- no cuenta\n---\n# Presente\n\n'
        '_Marca #presente._\n\n- 1\n- 2\n- 3\n- 4\n- 5\n- 6\n',
      );

      expect(lines, ['1', '2', '3', '4', '5']);
      expect(parsePresente('---\n- no cuenta\n--- \n- si\n'), ['si']);
    });

    test('archivo inexistente falla, no devuelve vacío', () {
      expect(
        PresenteDataSource().read('${root.path}/presente.md'),
        throwsA(isA<FileSystemException>()),
      );
    });
  });
}
