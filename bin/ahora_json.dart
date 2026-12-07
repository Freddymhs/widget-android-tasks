/// Escribe en stdout el JSON de la tarjeta «Ahora». Solo lectura.
library;

import 'dart:convert';
import 'dart:io';

import 'package:logging/logging.dart';
import 'package:widget_android_tasks/routine_widget.dart';

Future<void> main() async {
  Logger.root.onRecord.listen(
    (record) => stderr.writeln(
      '${record.loggerName}: ${record.message} ${record.error ?? ''}',
    ),
  );
  final document = await loadWheelDocument(env: Platform.environment);
  stdout.writeln(jsonEncode(document));
  await stdout.flush();
}
