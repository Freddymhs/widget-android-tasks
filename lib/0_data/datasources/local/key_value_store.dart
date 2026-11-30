/// Texto por clave. Separa el último dato del plugin de Flutter.
abstract class KeyValueStore {
  String? getString(String key);

  Future<void> setString(String key, String value);
}
