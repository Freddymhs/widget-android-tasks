import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:widget_android_tasks/routine_widget.dart';

const _weekdays = ['lun', 'mar', 'mie', 'jue', 'vie'];

Map<String, Object?> _item(
  String id,
  String kind,
  List<Map<String, Object>> slots, {
  bool mark = false,
  List<String> replaces = const [],
}) =>
    {
      'id': id,
      'tipo': kind,
      'accion': id,
      'comando': '/$id',
      'detalle': null,
      if (mark) 'marca': true,
      if (replaces.isNotEmpty) 'reemplaza': replaces,
      'cuando': slots,
    };

final Map<String, Object> _routine = {
  'version': 1,
  'items': [
    _item('aurora', 'elemental', [
      {'hora': '05:30'},
    ]),
    _item('taller', 'sprint', [
      {'hora': '08:15', 'dias': _weekdays},
    ]),
    _item(
      'pausa',
      'ritual',
      [
        {'hora': '09:45'},
      ],
      mark: true,
    ),
    _item('banco', 'practica', [
      {'hora': '13:00', 'dias': _weekdays},
    ]),
    _item(
      'relevo',
      'elemental',
      [
        {
          'hora': '13:00',
          'dias': ['mar', 'jue'],
        },
      ],
      replaces: ['banco'],
    ),
    _item('quincena', 'sprint', [
      {
        'hora': '10:30',
        'diasDelMes': [1, 15],
      },
    ]),
    _item('impar-sabado', 'practica', [
      {
        'hora': '15:00',
        'dias': ['sab'],
        'semana': 'impar',
      },
    ]),
    _item('par-sabado', 'practica', [
      {
        'hora': '15:00',
        'dias': ['sab'],
        'semana': 'par',
      },
    ]),
    _item('cierre', 'ritual', [
      {'hora': '22:00'},
    ]),
  ],
};

void main() {
  late Directory root;
  late Map<String, String> env;

  void writeFile(String name, String content) =>
      File('${root.path}/$name').writeAsStringSync(content);

  setUp(() {
    root = Directory.systemTemp.createTempSync('rueda_');
    env = {'HOME': root.path, 'VISTA_CONFIG': '${root.path}/vista.json'};
    writeFile('avisos.json', jsonEncode(_routine));
    writeFile('modo.json', jsonEncode({'mode': 'normal'}));
    writeFile(
      'vista.json',
      jsonEncode({
        'casosDir': '~/casos',
        'presenteArchivo': '~/presente.md',
        'avisosArchivo': '~/avisos.json',
        'modoArchivo': '~/modo.json',
      }),
    );
  });

  tearDown(() => root.deleteSync(recursive: true));

  Future<Map<String, dynamic>> at(DateTime now) async {
    final doc = await loadWheelDocument(env: env, clock: () => now);
    return jsonDecode(jsonEncode(doc)) as Map<String, dynamic>;
  }

  List<String> current(Map<String, dynamic> doc) =>
      ((doc['current'] as Map)['entries'] as List)
          .map((e) => (e as Map)['action'] as String)
          .toList();

  // 2026-12-07 es lunes, semana ISO 50.
  test('muestra el bloque en curso y hasta cuándo dura', () async {
    final doc = await at(DateTime(2026, 12, 7, 9, 30));

    expect(current(doc), ['taller']);
    expect((doc['current'] as Map)['time'], '08:15');
    expect((doc['current'] as Map)['until'], '13:00');
    expect((doc['next'] as Map)['text'], 'banco');
  });

  test('una marca no corta el bloque y se muestra aparte', () async {
    final doc = await at(DateTime(2026, 12, 7, 10, 5));

    expect(current(doc), ['taller']);
    expect(doc['marks'], ['pausa']);
  });

  test('la marca se apaga pasado su rato', () async {
    final doc = await at(DateTime(2026, 12, 7, 11));

    expect(doc['marks'], isEmpty);
  });

  test('de madrugada sigue el último bloque del día anterior', () async {
    final doc = await at(DateTime(2026, 12, 7, 2));

    expect(current(doc), ['cierre']);
    expect((doc['current'] as Map)['until'], '05:30');
  });

  test('un item reemplaza a otro el mismo día', () async {
    final tuesday = await at(DateTime(2026, 12, 8, 15));
    final monday = await at(DateTime(2026, 12, 7, 15));

    expect(current(tuesday), ['relevo']);
    expect(current(monday), ['banco']);
  });

  test('lo quincenal aparece solo su día y destacado', () async {
    final day = await at(DateTime(2026, 12, 15, 11, 30));
    final other = await at(DateTime(2026, 12, 16, 11, 30));

    expect(current(day), ['quincena']);
    expect(
      (((day['current'] as Map)['entries'] as List).single as Map)['rare'],
      isTrue,
    );
    expect(current(other), ['taller']);
  });

  test('el sábado alterna según la semana', () async {
    final even = await at(DateTime(2026, 12, 12, 17));
    final odd = await at(DateTime(2026, 12, 19, 17));

    expect(current(even), ['par-sabado']);
    expect(current(odd), ['impar-sabado']);
  });

  test('en modo laboral no muestra búsqueda ni práctica', () async {
    writeFile('modo.json', jsonEncode({'mode': 'laboral'}));

    final doc = await at(DateTime(2026, 12, 7, 15));

    expect(current(doc), ['aurora']);
  });

  test('la rueda trae las horas vecinas con la actual al centro', () async {
    final doc = await at(DateTime(2026, 12, 7, 9, 30));
    final wheel = (doc['wheel'] as List).cast<Map<String, dynamic>>();

    expect(
      wheel.map((row) => '${row['offset']} ${row['time']}'),
      ['-2 22:00', '-1 05:30', '0 08:15', '1 13:00', '2 22:00'],
    );
  });

  test('pide releer al llegar la hora y como mucho en un minuto', () async {
    final near = await at(DateTime(2026, 12, 7, 12, 59, 40));
    final far = await at(DateTime(2026, 12, 7, 9, 30));

    expect(near['refreshSeconds'], 20);
    expect(far['refreshSeconds'], 60);
  });

  test('sin avisosArchivo no hay tarjeta', () async {
    writeFile(
      'vista.json',
      jsonEncode({'casosDir': '~/casos', 'presenteArchivo': '~/presente.md'}),
    );

    final doc = await at(DateTime(2026, 12, 7, 9));

    expect(doc['hidden'], isTrue);
  });

  test('un archivo roto se avisa en la tarjeta', () async {
    writeFile('avisos.json', '{');

    final doc = await at(DateTime(2026, 12, 7, 9));

    expect(doc['alert'], contains('avisos.json'));
  });

  Map<String, Object> single(Map<String, Object> changes) => {
        'items': [
          {
            'id': 'uno',
            'tipo': 'ritual',
            'accion': 'uno',
            'cuando': [
              {'hora': '08:15'},
            ],
            ...changes,
          },
        ],
      };

  const invalid = <String, Map<String, Object>>{
    'un comando que no es texto': {'comando': 5},
    'una lista de reemplazos con números': {
      'reemplaza': [1],
    },
    'días que no son lista': {
      'cuando': [
        {'hora': '08:15', 'dias': 'lun'},
      ],
    },
    'una hora sin minutos': {
      'cuando': [
        {'hora': '7'},
      ],
    },
    'una hora fuera de rango': {
      'cuando': [
        {'hora': '25:00'},
      ],
    },
    'una semana que no es par ni impar': {
      'cuando': [
        {'hora': '08:15', 'semana': 'Par'},
      ],
    },
  };
  for (final MapEntry(key: name, value: changes) in invalid.entries) {
    test('avisa el archivo ante $name', () async {
      writeFile('avisos.json', jsonEncode(single(changes)));

      final doc = await at(DateTime(2026, 12, 7, 9));

      expect(doc['alert'], contains('avisos.json'));
    });
  }

  test('un modo que no es texto no tumba la tarjeta', () async {
    writeFile('modo.json', jsonEncode({'mode': 1}));

    final doc = await at(DateTime(2026, 12, 7, 9, 30));

    expect(current(doc), ['taller']);
  });

  test('una clave opcional vacía cuenta como ausente', () async {
    writeFile(
      'vista.json',
      jsonEncode({
        'casosDir': '~/casos',
        'presenteArchivo': '~/presente.md',
        'avisosArchivo': '~/avisos.json',
        'modoArchivo': null,
      }),
    );

    final doc = await at(DateTime(2026, 12, 7, 9, 30));

    expect(current(doc), ['taller']);
  });
}
