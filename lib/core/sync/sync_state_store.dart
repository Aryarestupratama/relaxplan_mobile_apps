import 'package:relaxplan/core/db/app_database.dart';

/// Membaca dan menulis tabel `sync_state` (ENT-L02): `device_id`, `cursor`,
/// `last_synced_at`. Kursor buram: disimpan dan dikirim apa adanya
/// (RULE-P038).
class SyncStateStore {
  SyncStateStore(this._db, {required this._newId});

  static const String deviceIdKey = 'device_id';
  static const String cursorKey = 'cursor';
  static const String lastSyncedAtKey = 'last_synced_at';

  final AppDatabase _db;
  final String Function() _newId;

  Future<String?> _read(String key) async {
    final SyncStateEntry? row = await (_db.select(
      _db.syncStateEntries,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> _write(String key, String value) async {
    await _db
        .into(_db.syncStateEntries)
        .insertOnConflictUpdate(
          SyncStateEntriesCompanion.insert(key: key, value: value),
        );
  }

  Future<void> _delete(String key) async {
    await (_db.delete(
      _db.syncStateEntries,
    )..where((s) => s.key.equals(key))).go();
  }

  /// UUID per instalasi; dibuat sekali.
  Future<String> deviceId() async {
    final String? existing = await _read(deviceIdKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final String created = _newId();
    await _write(deviceIdKey, created);
    return created;
  }

  Future<String?> cursor() => _read(cursorKey);

  Future<void> setCursor(String cursor) => _write(cursorKey, cursor);

  Future<void> clearCursor() => _delete(cursorKey);

  Future<String?> lastSyncedAt() => _read(lastSyncedAtKey);

  Future<void> setLastSyncedAt(String isoTime) =>
      _write(lastSyncedAtKey, isoTime);
}
