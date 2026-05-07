import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../2_application/screens/task_home_screen.dart';
import '../../2_application/screens/task_detail_screen.dart';

/// ============================================================
/// ROUTER CONFIG - Configuracion de navegacion con go_router
/// ============================================================
///
/// Uso:
/// - context.go('/') - Navega a home
/// - context.go('/task/123') - Navega a detalle de task
/// - context.push('/task/123') - Push a detalle (mantiene back button)
/// - context.pop() - Vuelve atras

/// Rutas nombradas (para evitar strings magicos)
abstract class AppRoutes {
  static const String home = '/';
  static const String taskDetail = '/task/:id';

  /// Genera la ruta de detalle con el ID
  static String taskDetailPath(String id) => '/task/$id';
}

/// Configuracion del router
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  debugLogDiagnostics: true,
  routes: [
    // ============== HOME ==============
    GoRoute(
      path: AppRoutes.home,
      name: 'home',
      builder: (context, state) => const TaskHomeScreen(),
    ),

    // ============== TASK DETAIL ==============
    //! DELETE - Este es un ejemplo de ruta con parametros
    GoRoute(
      path: AppRoutes.taskDetail,
      name: 'taskDetail',
      builder: (context, state) {
        final taskId = state.pathParameters['id']!;
        return TaskDetailScreen(taskId: taskId);
      },
    ),
  ],

  // Manejo de errores de navegacion
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Error')),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Pagina no encontrada',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            state.uri.toString(),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go(AppRoutes.home),
            child: const Text('Volver al inicio'),
          ),
        ],
      ),
    ),
  ),
);
