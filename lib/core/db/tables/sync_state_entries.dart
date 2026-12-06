import 'package:drift/drift.dart';

/// ENT-L02: pasangan kunci dan nilai (`device_id`, `cursor`,
/// `last_synced_at`, `schema_version`). Kursor diperlakukan buram (RULE-P038).
@DataClassName('SyncStateEntry')
class SyncStateEntries extends Table {
  @override
  String get tableName => 'sync_state';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{key};
}
