import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

/// ============================================================
/// BLOC OBSERVER - Observador global para debug de BLoC
/// ============================================================
///
/// Uso:
/// En main.dart: Bloc.observer = AppBlocObserver();
///
/// Esto logeara todos los eventos, cambios y errores de todos los BLoCs

final _logger = Logger('BlocObserver');

class AppBlocObserver extends BlocObserver {
  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);
    _logger.fine('onCreate(${bloc.runtimeType})');
  }

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    _logger.fine('onEvent(${bloc.runtimeType}, $event)');
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    _logger.fine('onChange(${bloc.runtimeType}, $change)');
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    _logger.fine('onTransition(${bloc.runtimeType}, $transition)');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    _logger.severe('onError(${bloc.runtimeType}, $error)', error, stackTrace);
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    super.onClose(bloc);
    _logger.fine('onClose(${bloc.runtimeType})');
  }
}
