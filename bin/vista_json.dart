/// Escribe en stdout el JSON que pinta la extensión de GNOME. Solo lectura.
library;

import 'dart:convert';
import 'dart:io';

import 'package:logging/logging.dart';
import 'package:widget_android_tasks/desktop_widget.dart';

Future<void> main() async {
  Logger.root.onRecord.listen(
    (record) => stderr.writeln(
      '${record.loggerName}: ${record.message} ${record.error ?? ''}',
    ),
  );
  final document = await loadDesktopWidgetDocument(env: Platform.environment);
  stdout.writeln(jsonEncode(document));
  await stdout.flush();
  // El cliente HTTP puede dejar conexiones vivas: no hay que esperarlas.
  exit(0);
}
