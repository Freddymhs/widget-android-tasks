import 'package:shared_preferences/shared_preferences.dart';

import 'key_value_store.dart';

/// Almacenamiento de la app Flutter.
class PreferencesStore implements KeyValueStore {
  final SharedPreferences preferences;

  PreferencesStore(this.preferences);

  @override
  String? getString(String key) => preferences.getString(key);

  @override
  Future<void> setString(String key, String value) async {
    await preferences.setString(key, value);
  }
}
