import 'dart:io';

import 'key_value_store.dart';

/// Un archivo por clave, para el ejecutable sin Flutter.
class FileStore implements KeyValueStore {
  final String directory;

  FileStore(this.directory);

  File _file(String key) => File('$directory/$key.json');

  @override
  String? getString(String key) {
    final file = _file(key);
    return file.existsSync() ? file.readAsStringSync() : null;
  }

  /// Escribe aparte y renombra: un corte no deja el dato a medias.
  @override
  Future<void> setString(String key, String value) async {
    await Directory(directory).create(recursive: true);
    final draft = File('${_file(key).path}.$pid');
    await draft.writeAsString(value, flush: true);
    await draft.rename(_file(key).path);
  }
}
