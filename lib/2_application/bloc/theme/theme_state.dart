import 'package:equatable/equatable.dart';

/// ============================================================
/// THEME STATE - Estado del tema de la aplicacion
/// ============================================================
///
/// Este estado se persiste automaticamente gracias a HydratedCubit.

class ThemeState extends Equatable {
  final bool isDarkMode;

  const ThemeState({required this.isDarkMode});

  /// Estado inicial: tema claro
  factory ThemeState.light() => const ThemeState(isDarkMode: false);

  /// Estado: tema oscuro
  factory ThemeState.dark() => const ThemeState(isDarkMode: true);

  /// Deserializa desde JSON (para HydratedBloc)
  factory ThemeState.fromJson(Map<String, dynamic> json) {
    return ThemeState(isDarkMode: json['isDarkMode'] as bool? ?? false);
  }

  /// Serializa a JSON (para HydratedBloc)
  Map<String, dynamic> toJson() {
    return {'isDarkMode': isDarkMode};
  }

  @override
  List<Object?> get props => [isDarkMode];
}
