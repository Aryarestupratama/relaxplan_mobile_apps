import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/pull_applier.dart';

JsonMap _sleep(
  String id,
  String updatedAt, {
  bool deleted = false,
  String bedtime = '22:30:00',
  String wakeTime = '06:00:00',
}) => <String, Object?>{
  'entity': 'sleep_log',
  'id': id,
  'deleted': deleted,
  'updated_at': updatedAt,
  'data': deleted
      ? <String, Object?>{}
      : <String, Object?>{
          'sleep_date': '2026-12-17',
          'bedtime': bedtime,
          'wake_time': wakeTime,
        },
};

void main() {
  late AppDatabase db;
  late PullApplier applier;
  const Set<String> none = <String>{};

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    applier = PullApplier(db);
  });
  tearDown(() => db.close());

  Future<PullApplyResult> apply(
    List<JsonMap> changes, {
    Set<String> pending = none,
  }) => applier.apply(changes, pendingKeys: pending, forceKeys: none);

  test('sleep_log baru ditulis; jam HH:mm:ss disimpan sebagai HH:mm', () async {
    final PullApplyResult result = await apply(<JsonMap>[
      _sleep('s1', '2026-12-18T01:00:00.000000Z'),
    ]);
    expect(result.applied, 1);
    final SleepLog row = await db.select(db.sleepLogs).getSingle();
    expect(row.sleepDate, '2026-12-17');
    expect(row.bedtime, '22:30');
    expect(row.wakeTime, '06:00');
    expect(row.updatedAt, '2026-12-18T01:00:00.000000Z');
  });

  test('perubahan lebih baru menimpa; yang lebih lama dilewati', () async {
    await apply(<JsonMap>[_sleep('s1', '2026-12-18T01:00:00.000000Z')]);
    final PullApplyResult newer = await apply(<JsonMap>[
      _sleep('s1', '2026-12-18T02:00:00.000000Z', bedtime: '23:00'),
    ]);
    expect(newer.applied, 1);
    expect((await db.select(db.sleepLogs).getSingle()).bedtime, '23:00');

    final PullApplyResult older = await apply(<JsonMap>[
      _sleep('s1', '2026-12-18T00:30:00.000000Z', bedtime: '21:00'),
    ]);
    expect(older.skipped, 1);
    expect((await db.select(db.sleepLogs).getSingle()).bedtime, '23:00');
  });

  test('tombstone menghapus baris lokal', () async {
    await apply(<JsonMap>[_sleep('s1', '2026-12-18T01:00:00.000000Z')]);
    final PullApplyResult result = await apply(<JsonMap>[
      _sleep('s1', '2026-12-18T03:00:00.000000Z', deleted: true),
    ]);
    expect(result.applied, 1);
    expect(await db.select(db.sleepLogs).get(), isEmpty);
  });

  test('baris dengan mutasi menunggu tidak ditimpa', () async {
    final PullApplyResult result = await apply(
      <JsonMap>[_sleep('s1', '2026-12-18T01:00:00.000000Z')],
      pending: <String>{'sleep_log:s1'},
    );
    expect(result.skipped, 1);
    expect(await db.select(db.sleepLogs).get(), isEmpty);
  });

  test('jam yang bukan jam dihitung tidak valid, tanpa menulis', () async {
    final PullApplyResult result = await apply(<JsonMap>[
      _sleep('s1', '2026-12-18T01:00:00.000000Z', bedtime: '25:00'),
    ]);
    expect(result.invalid, 1);
    expect(await db.select(db.sleepLogs).get(), isEmpty);
  });
}
