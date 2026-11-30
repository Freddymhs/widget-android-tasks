import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:widget_android_tasks/0_data/datasources/local/file_store.dart';
import 'package:widget_android_tasks/0_data/datasources/local/snapshot_store.dart';

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('vista_store_'));
  tearDown(() => root.deleteSync(recursive: true));

  test('lo guardado se lee desde otra instancia, aun sin carpeta previa',
      () async {
    final directory = '${root.path}/no/existe';

    await FileStore(directory).setString('clave', 'primero');
    await FileStore(directory).setString('clave', 'segundo');

    expect(FileStore(directory).getString('clave'), 'segundo');
    expect(Directory(directory).listSync(), hasLength(1));
  });

  test('una copia ilegible cuenta como sin dato, no revienta', () {
    final store = SnapshotStore(FileStore(root.path));
    File('${root.path}/daily_view_clave.json').writeAsBytesSync([0xff, 0xfe]);

    expect(store.read('clave', (data) => data), isNull);
  });

  test('una clave nunca guardada es null', () {
    expect(FileStore(root.path).getString('nada'), isNull);
  });
}
