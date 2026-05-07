import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '0_data/datasources/local/task_local_datasource.dart';
import '0_data/datasources/remote/task_remote_datasource.dart';
import '0_data/repositories/task_repository_impl.dart';
import '1_domain/repositories/task_repository.dart';
import '1_domain/usecases/task/create_task_usecase.dart';
import '1_domain/usecases/task/delete_task_usecase.dart';
import '1_domain/usecases/task/get_tasks_usecase.dart';
import '1_domain/usecases/task/update_task_usecase.dart';
import '2_application/bloc/task/task_bloc.dart';
import '2_application/bloc/theme/theme_cubit.dart';
import '3_utils/config/env_config.dart';
import '3_utils/config/supabase_config.dart';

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

final getIt = GetIt.instance;

/// Inicializa todas las dependencias
///
/// Llamar en main.dart antes de runApp()
Future<void> setupServiceLocator() async {
  // ============== EXTERNAL ==============
  // Dependencias externas (Supabase, SharedPreferences, etc.)

  await EnvConfig.init();
  await SupabaseConfig.init();

  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  // ============== DATA SOURCES ==============
  //! DELETE - Registra tus propios DataSources aqui

  getIt.registerSingleton<TaskRemoteDataSource>(
    TaskRemoteDataSourceImpl(),
  );

  getIt.registerSingleton<TaskLocalDataSource>(
    TaskLocalDataSourceImpl(),
  );

  // ============== REPOSITORIES ==============
  //! DELETE - Registra tus propios Repositories aqui

  getIt.registerSingleton<TaskRepository>(
    TaskRepositoryImpl(
      remoteDataSource: getIt<TaskRemoteDataSource>(),
      localDataSource: getIt<TaskLocalDataSource>(),
    ),
  );

  // ============== USE CASES ==============
  //! DELETE - Registra tus propios UseCases aqui

  getIt.registerSingleton(
    GetTasksUseCase(getIt<TaskRepository>()),
  );

  getIt.registerSingleton(
    CreateTaskUseCase(getIt<TaskRepository>()),
  );

  getIt.registerSingleton(
    UpdateTaskUseCase(getIt<TaskRepository>()),
  );

  getIt.registerSingleton(
    DeleteTaskUseCase(getIt<TaskRepository>()),
  );

  // ============== BLOCS / CUBITS ==============

  // Theme Cubit - MANTENER (util para cualquier app)
  getIt.registerSingleton(ThemeCubit());

  //! DELETE - Registra tus propios BLoCs aqui
  getIt.registerSingleton(
    TaskBloc(
      getTasksUseCase: getIt<GetTasksUseCase>(),
      createTaskUseCase: getIt<CreateTaskUseCase>(),
      updateTaskUseCase: getIt<UpdateTaskUseCase>(),
      deleteTaskUseCase: getIt<DeleteTaskUseCase>(),
    ),
  );
}

/// Resetea todas las dependencias (util para testing)
Future<void> resetServiceLocator() async {
  await getIt.reset();
}
