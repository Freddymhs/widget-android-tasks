import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '2_application/bloc/task/task_bloc.dart';
import '2_application/bloc/theme/theme_cubit.dart';
import '2_application/bloc/theme/theme_state.dart';
import '3_utils/config/router_config.dart';
import '3_utils/config/theme.dart';
import 'injection_container.dart';

/// ============================================================
/// APP - Widget raiz de la aplicacion
/// ============================================================
///
/// Responsabilidades:
/// - Proveer BLoCs/Cubits globales
/// - Configurar MaterialApp con tema y router
/// - Escuchar cambios de tema

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Theme Cubit - maneja dark/light mode
        BlocProvider<ThemeCubit>(
          create: (_) => getIt<ThemeCubit>(),
        ),

        //! DELETE - Agrega tus propios BLoCs/Cubits aqui
        BlocProvider<TaskBloc>(
          create: (_) => getIt<TaskBloc>(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp.router(
            // ============== APP INFO ==============
            title: 'Flutter Starter Clean Architecture',
            debugShowCheckedModeBanner: false,

            // ============== THEME ==============
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeState.isDarkMode ? ThemeMode.dark : ThemeMode.light,

            // ============== ROUTING ==============
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
