import 'package:flutter_test/flutter_test.dart';
import 'package:widget_android_tasks/3_utils/config/view_config.dart';

const _home = '/home/ejemplo';

void main() {
  test('lee rutas, expande ~ y listas ocultas', () {
    final config = ViewConfig.parse(
      '{"casosDir":"~/casos","casosPrefijo":"caso-",'
      '"presenteArchivo":"/datos/presente.md",'
      '"listasOcultas":["Lista A"]}',
      home: _home,
    );

    expect(config.casesDir, '/home/ejemplo/casos');
    expect(config.casesPrefix, 'caso-');
    expect(config.presenteFile, '/datos/presente.md');
    expect(config.hiddenLists, {'Lista A'});
  });

  test('lee a qué grupo va cada lista, en orden', () {
    final config = ViewConfig.parse(
      '{"casosDir":"/c","presenteArchivo":"/p",'
      '"listasEmpleo":["A"],"listasCasa":["B"],"listasIdeas":["D","C"],'
      '"listasResumidas":["E / F"],"listasPorDecidir":["G"]}',
      home: _home,
    );

    expect(config.employmentLists, {'A'});
    expect(config.homeLists, ['B']);
    expect(config.ideaLists, ['D', 'C']);
    expect(config.summarizedLists, ['E / F']);
    expect(config.undecidedLists, {'G'});
  });

  test('prefijo y listas ocultas son opcionales', () {
    final config = ViewConfig.parse(
      '{"casosDir":"/casos","presenteArchivo":"/p.md"}',
      home: _home,
    );

    expect(config.casesPrefix, isEmpty);
    expect(config.hiddenLists, isEmpty);
  });

  test('una ruta obligatoria ausente es FormatException', () {
    expect(
      () => ViewConfig.parse('{"casosDir":"/casos"}', home: _home),
      throwsFormatException,
    );
  });

  test('un tipo equivocado es FormatException', () {
    expect(
      () => ViewConfig.parse(
        '{"casosDir":"/c","presenteArchivo":"/p","listasOcultas":"A"}',
        home: _home,
      ),
      throwsFormatException,
    );
  });

  test('la ruta del archivo respeta VISTA_CONFIG y XDG_CONFIG_HOME', () {
    expect(viewConfigPath({'VISTA_CONFIG': '/x/v.json'}), '/x/v.json');
    expect(
      viewConfigPath({'XDG_CONFIG_HOME': '/cfg', 'HOME': _home}),
      '/cfg/widget-android-tasks/vista.json',
    );
    expect(
      viewConfigPath({'HOME': _home}),
      '/home/ejemplo/.config/widget-android-tasks/vista.json',
    );
    // Vacía es lo mismo que no definida.
    expect(
      viewConfigPath(
        {'VISTA_CONFIG': '', 'XDG_CONFIG_HOME': '', 'HOME': _home},
      ),
      '/home/ejemplo/.config/widget-android-tasks/vista.json',
    );
  });

  test('el ejemplo versionado se puede leer', () async {
    final config = await loadViewConfig({
      'VISTA_CONFIG': 'vista.example.json',
      'HOME': _home,
    });

    expect(config.casesDir, startsWith(_home));
  });
}
