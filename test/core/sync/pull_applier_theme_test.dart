import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/pull_applier.dart';

JsonMap _settings(String updatedAt, Map<String, Object?> data) {
  return <String, Object?>{
    'entity': 'settings',
    'id': 'me',
    'deleted': false,
    'updated_at': updatedAt,
    'data': data,
  };
}

void main() {
  late AppDatabase db;
  late PullApplier applier;
  const Set<String> none = <String>{};

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    applier = PullApplier(db);
    // Baris `me` dibuat saat basis data dibuat; cap waktu lama agar pull menang.
    await (db.update(
      db.userSettings,
    )..where((s) => s.id.equals('me'))).write(
      const UserSettingsCompanion(updatedAt: Value('2026-12-01T00:00:00.000Z')),
    );
  });
  tearDown(() => db.close());

  Future<SettingsRow> row() => db.select(db.userSettings).getSingle();

  test('pull menyimpan tema dari server', () async {
    await applier.apply(
      <JsonMap>[
        _settings('2026-12-19T09:00:00.000000Z', <String, Object?>{
          'theme': 'mint',
        }),
      ],
      pendingKeys: none,
      forceKeys: none,
    );
    expect((await row()).theme, 'mint');
  });

  test('pull tanpa tema tidak mengubah tema lokal', () async {
    await applier.apply(
      <JsonMap>[
        _settings('2026-12-19T09:00:00.000000Z', <String, Object?>{
          'theme': 'persik',
        }),
        _settings('2026-12-19T10:00:00.000000Z', <String, Object?>{
          'bedtime': '22:00',
        }),
      ],
      pendingKeys: none,
      forceKeys: none,
    );
    final SettingsRow r = await row();
    expect(r.theme, 'persik');
    expect(r.bedtime, '22:00');
  });
}
