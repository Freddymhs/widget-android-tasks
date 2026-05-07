import 'package:hydrated_bloc/hydrated_bloc.dart';

import 'theme_state.dart';

/// ============================================================
/// THEME CUBIT - Maneja el estado del tema (dark/light)
/// ============================================================
///
/// Usa HydratedCubit para persistir el tema automaticamente.
/// El usuario puede cambiar el tema y se guarda en disco.
///
/// Uso en widgets:
/// ```dart
/// // Leer estado
/// final isDark = context.watch<ThemeCubit>().state.isDarkMode;
///
/// // Cambiar tema
/// context.read<ThemeCubit>().toggleTheme();
/// ```

class ThemeCubit extends HydratedCubit<ThemeState> {
  ThemeCubit() : super(ThemeState.light());

  /// Alterna entre tema claro y oscuro
  void toggleTheme() {
    emit(ThemeState(isDarkMode: !state.isDarkMode));
  }

  /// Establece el modo oscuro
  void setDarkMode({required bool isDarkMode}) {
    emit(ThemeState(isDarkMode: isDarkMode));
  }

  /// Establece tema claro
  void setLightMode() => setDarkMode(isDarkMode: false);

  /// Establece tema oscuro
  void setDarkModeOn() => setDarkMode(isDarkMode: true);

  @override
  ThemeState? fromJson(Map<String, dynamic> json) {
    try {
      return ThemeState.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(ThemeState state) {
    try {
      return state.toJson();
    } catch (_) {
      return null;
    }
  }
}
