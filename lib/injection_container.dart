import 'dart:io';

import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '0_data/datasources/local/case_folders_datasource.dart';
import '0_data/datasources/local/preferences_store.dart';
import '0_data/datasources/local/presente_datasource.dart';
import '0_data/datasources/local/snapshot_store.dart';
import '0_data/datasources/local/task_local_datasource.dart';
import '0_data/datasources/remote/task_remote_datasource.dart';
import '0_data/repositories/daily_view_repository_impl.dart';
import '0_data/repositories/task_repository_impl.dart';
import '1_domain/repositories/task_repository.dart';
import '1_domain/usecases/task/get_tasks_usecase.dart';
import '2_application/bloc/daily_view/daily_view_cubit.dart';
import '2_application/bloc/task/task_bloc.dart';
import '2_application/bloc/theme/theme_cubit.dart';
import '3_utils/config/env_config.dart';
import '3_utils/config/view_config.dart';

/// ============================================================
/// INJECTION CONTAINER - Configuracion de dependencias con GetIt
/// ============================================================
///
/// GetIt es un Service Locator que permite:
/// - Registrar dependencias una sola vez
/// - Obtenerlas desde cualquier parte de la app
/// - Facilitar testing con mocks
///
/// Uso:
/// ```dart
/// final bloc = getIt<TaskBloc>();
/// ```

final GetIt getIt = GetIt.instance;

/// Inicializa todas las dependencias
///
/// Llamar en main.dart antes de runApp()
Future<void> setupServiceLocator() async {
  // ============== EXTERNAL ==============
  // Dependencias externas (SharedPreferences, etc.)

  await EnvConfig.init();

  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  // ============== DATA SOURCES ==============
  // ignore: cascade_invocations — registros secuenciales: cada uno depende del anterior
  getIt
    ..registerSingleton<TaskRemoteDataSource>(
      TaskRemoteDataSourceImpl(apiKey: () => EnvConfig.tasksApiKey),
    )
    ..registerSingleton<TaskLocalDataSource>(
      TaskLocalDataSourceImpl(sharedPreferences: getIt<SharedPreferences>()),
    );

  // ============== REPOSITORIES ==============
  // ignore: cascade_invocations — depende de DataSources registrados arriba
  getIt.registerSingleton<TaskRepository>(
    TaskRepositoryImpl(
      remoteDataSource: getIt<TaskRemoteDataSource>(),
      localDataSource: getIt<TaskLocalDataSource>(),
    ),
  );

  // ============== USE CASES ==============
  // ignore: cascade_invocations — depende de TaskRepository registrado arriba
  getIt.registerSingleton(GetTasksUseCase(getIt<TaskRepository>()));

  // ============== BLOCS / CUBITS ==============
  // ignore: cascade_invocations — GetTasksUseCase debe estar registrado antes de TaskBloc
  getIt
    ..registerSingleton(ThemeCubit())
    ..registerSingleton(
      TaskBloc(getTasksUseCase: getIt<GetTasksUseCase>()),
    );
}

/// Dependencias de la vista diaria de escritorio
Future<void> setupDesktopServiceLocator() async {
  await EnvConfig.init();
  final sharedPreferences = await SharedPreferences.getInstance();

  getIt.registerSingleton(
    DailyViewCubit(
      DailyViewRepositoryImpl(
        remote: TaskRemoteDataSourceImpl(apiKey: () => EnvConfig.tasksApiKey),
        cases: CaseFoldersDataSource(),
        presente: PresenteDataSource(),
        store: SnapshotStore(PreferencesStore(sharedPreferences)),
        loadConfig: () => loadViewConfig(Platform.environment),
      ),
    ),
  );
}

/// Resetea todas las dependencias (util para testing)
Future<void> resetServiceLocator() async {
  await getIt.reset();
}
