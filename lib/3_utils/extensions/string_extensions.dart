/// ============================================================
/// STRING EXTENSIONS - Extensiones utiles para String
/// ============================================================

extension StringExtensions on String {
  /// Capitaliza la primera letra
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  /// Capitaliza cada palabra
  String capitalizeEachWord() {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize()).join(' ');
  }

  /// Valida si es un email valido
  bool isValidEmail() {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(this);
  }

  /// Valida si esta vacio o solo tiene espacios
  bool get isBlank => trim().isEmpty;

  /// Lo contrario de isBlank
  bool get isNotBlank => !isBlank;

  /// Obtiene las primeras N palabras
  String getFirstWords(int count) {
    final words = split(' ');
    return words.take(count).join(' ');
  }

  /// Trunca el string a N caracteres con ellipsis
  String truncate(int maxLength, {String ellipsis = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - ellipsis.length)}$ellipsis';
  }

  /// Convierte a slug (url-friendly)
  String toSlug() {
    return toLowerCase()
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(RegExp(r'\s+'), '-');
  }

  /// Remueve todos los espacios en blanco
  String removeWhitespace() {
    return replaceAll(RegExp(r'\s+'), '');
  }
}
