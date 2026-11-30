import 'dart:convert';

import 'package:logging/logging.dart';

import '../../../3_utils/daily_view_constants.dart';
import 'key_value_store.dart';

final _logger = Logger('SnapshotStore');

const _keyAt = 'at';
const _keyData = 'data';

/// Último dato bueno de cada fuente, en el almacenamiento propio de cada vista.
class SnapshotStore {
  final KeyValueStore store;

  SnapshotStore(this.store);

  Future<void> save(String key, Object data, DateTime at) async {
    await store.setString(
      '${DailyViewConstants.cacheKeyPrefix}$key',
      jsonEncode({_keyAt: at.toIso8601String(), _keyData: data}),
    );
  }

  ({T data, DateTime at})? read<T>(String key, T Function(Object) decode) {
    try {
      final stored = store.getString(
        '${DailyViewConstants.cacheKeyPrefix}$key',
      );
      if (stored == null) return null;
      final json = jsonDecode(stored) as Map<String, dynamic>;
      return (
        data: decode(json[_keyData] as Object),
        at: DateTime.parse(json[_keyAt] as String),
      );
    } catch (error, stack) {
      _logger.warning('Dato guardado ilegible: $key', error, stack);
      return null;
    }
  }
}
