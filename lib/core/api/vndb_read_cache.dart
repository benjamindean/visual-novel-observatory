import 'dart:convert';
import 'dart:developer' as developer;

import 'package:crypto/crypto.dart';
import 'package:hive_ce/hive_ce.dart';

typedef _CachedVndbResponse = ({int savedAt, Map<String, dynamic> data});

class VndbReadCache {
  VndbReadCache([this._storage]);

  final Box<String>? _storage;
  final _memory = <String, _CachedVndbResponse>{};
  static const _limit = 180;

  String _id(String key) => sha256.convert(utf8.encode(key)).toString();

  Map<String, dynamic>? read(String key, {Duration? maxAge}) {
    final storage = _storage;
    final oldest = maxAge == null
        ? 0
        : DateTime.now().millisecondsSinceEpoch - maxAge.inMilliseconds;

    if (storage == null) {
      final entry = _memory[key];

      return entry != null && entry.savedAt >= oldest ? entry.data : null;
    }

    try {
      final stored = storage.get(_id(key));

      if (stored != null) {
        final split = stored.indexOf(':');

        final savedAt = int.parse(stored.substring(0, split));

        if (savedAt >= oldest) {
          return jsonDecode(stored.substring(split + 1))
              as Map<String, dynamic>;
        }
      }
    } catch (error, stackTrace) {
      developer.log(
        'Could not read VNDB cache.',
        error: error,
        stackTrace: stackTrace,
      );
    }

    return null;
  }

  Future<void> put(String key, Map<String, dynamic> data) async {
    final savedAt = DateTime.now().millisecondsSinceEpoch;
    final storage = _storage;

    if (storage == null) {
      _memory.remove(key);
      _memory[key] = (savedAt: savedAt, data: data);

      if (_memory.length > _limit) {
        _memory.remove(_memory.keys.first);
      }
      return;
    }

    try {
      await storage.put(_id(key), '$savedAt:${jsonEncode(data)}');

      if (storage.length > _limit) {
        final entries = storage.toMap().entries.map((entry) {
          final separator = entry.value.indexOf(':');
          final savedAt = separator < 0
              ? null
              : int.tryParse(entry.value.substring(0, separator));

          return (key: entry.key, savedAt: savedAt ?? 0);
        }).toList()..sort((a, b) => a.savedAt.compareTo(b.savedAt));
        await storage.deleteAll(
          entries.take(entries.length - _limit).map((entry) => entry.key),
        );
      }
    } catch (error, stackTrace) {
      developer.log(
        'Could not write VNDB cache.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
