import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:logging/logging.dart';
import 'package:path_provider/path_provider.dart';
import 'package:workmanager/workmanager.dart';

import '2_application/background/task_sync_worker.dart';
import '3_utils/app_constants.dart';
import '3_utils/bloc_observer.dart';
import 'app.dart';
import 'desktop_app.dart';
import 'injection_container.dart';

/// ============================================================
/// MAIN - Entry point de la aplicacion
/// ============================================================
///
/// Responsabilidades:
/// 1. Inicializar Flutter bindings
/// 2. Configurar HydratedBloc para persistencia
/// 3. Configurar logging
/// 4. Configurar BlocObserver
/// 5. Manejar errores globales
/// 6. Inicializar dependencias
/// 7. Ejecutar la app

final _logger = Logger('main');

void main() {
  // Envolver todo en un zone para capturar errores no manejados
  runZonedGuarded(
    () async {
      // 1. Inicializar Flutter bindings
      WidgetsFlutterBinding.ensureInitialized();

      // 2. Configurar logging
      _setupLogging();

      // 3. Configurar BlocObserver para monitorear todos los BLoCs
      Bloc.observer = AppBlocObserver();

      // 4. Manejar errores globales de Flutter
      FlutterError.onError = (errorDetails) {
        _logger.severe(
          'FlutterError',
          errorDetails.exception,
          errorDetails.stack,
        );
      };

      // Manejar errores que no son capturados por Flutter
      PlatformDispatcher.instance.onError = (error, stack) {
        _logger.severe('PlatformDispatcher error', error, stack);
        return true;
      };

      // El escritorio no usa nada de lo que sigue: ni plugins de Android ni
      // almacenamiento de estado (que en Linux caería en ~/Documents)
      if (Platform.isLinux) {
        await setupDesktopServiceLocator();
        runApp(const DesktopApp());
        return;
      }

      // 5. Configurar HydratedBloc para persistencia de estado
      final documentsDir = await getApplicationDocumentsDirectory();
      final storage = await HydratedStorage.build(
        storageDirectory: HydratedStorageDirectory(documentsDir.path),
      );
      HydratedBloc.storage = storage;

      // 6. Inicializar todas las dependencias
      await setupServiceLocator();

      // 7. Inicializar WorkManager para sync periódico en background
      await Workmanager().initialize(
        workManagerDispatcher,
        isInDebugMode: kDebugMode,
      );
      await Workmanager().registerPeriodicTask(
        AppConstants.workSyncTaskName,
        AppConstants.workSyncTaskId,
        frequency: const Duration(minutes: 15),
        existingWorkPolicy: ExistingWorkPolicy.keep,
      );

      // 8. Refresh desde el widget nativo (tap en título / alarm de 2 min)
      await HomeWidget.registerInteractivityCallback(widgetRefreshCallback);

      // 9. Ejecutar la app
      runApp(const App());
    },
    (error, stack) {
      // Errores no capturados por ninguna otra parte
      _logger.severe('Uncaught exception', error, stack);
    },
  );
}

/// Configura el sistema de logging
void _setupLogging() {
  // Habilitar logging jerarquico
  hierarchicalLoggingEnabled = true;

  // Nivel de log segun modo (debug = mas verboso)
  Logger.root.level = kDebugMode ? Level.FINE : Level.INFO;

  // Listener para imprimir logs
  Logger.root.onRecord.listen((record) {
    final message = '''
[${record.time}] ${record.level.name}: ${record.loggerName}
${record.message}
${record.error != null ? 'Error: ${record.error}\n' : ''}${record.stackTrace != null ? 'Stack: ${record.stackTrace}' : ''}''';

    // En debug, imprimir en consola
    if (kDebugMode) {
      // ignore: avoid_print
      print(message);
    }

    // En produccion, podrias enviar a un servicio como Sentry
    // if (kReleaseMode && record.level >= Level.WARNING) {
    //   Sentry.captureMessage(message);
    // }
  });

  _logger.info('Logging initialized');
}
