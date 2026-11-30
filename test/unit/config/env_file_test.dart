import 'package:flutter_test/flutter_test.dart';
import 'package:widget_android_tasks/3_utils/config/env_file.dart';

void main() {
  test('lee CLAVE=valor, sin comentarios ni comillas', () {
    final values = parseEnvFile('''
# comentario
SIMPLE=abc
 CON_ESPACIOS = def 
COMILLAS="g=h"
SIMPLES='i'
VACIA=
linea sin igual
''');

    expect(values, {
      'SIMPLE': 'abc',
      'CON_ESPACIOS': 'def',
      'COMILLAS': 'g=h',
      'SIMPLES': 'i',
      'VACIA': '',
    });
  });
}
