import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/sleep/data/sleep_log_repository.dart';

/// Outbox yang selalu gagal, untuk menguji atomisitas transaksi.
class _FailingOutbox extends Outbox {
  _FailingOutbox(super.db, {required super.newId, required super.clock});

  @override
  Future<void> enqueue({
    required SyncEntity entity,
    required SyncOp op,
    required String entityId,
    Map<String, Object?>? data,
  }) {
    throw StateError('antrean gagal');
  }
}

void main() {
  late AppDatabase db;
  late Outbox outbox;
  late SleepLogRepository repo;
  final DateTime now = DateTime.utc(2026, 12, 18, 1);

  setUp(() {
    int counter = 0;
    db = AppDatabase(NativeDatabase.memory());
    outbox = Outbox(db, newId: () => 'm-${++counter}', clock: () => now);
    repo = SleepLogRepository(
      db,
      outbox,
      newId: () => 's-${++counter}',
      clock: () => now,
    );
  });
  tearDown(() => db.close());

  test('save menulis baris lokal dan satu mutasi upsert', () async {
    final String id = await repo.save(
      sleepDate: '2026-12-18',
      bedtime: '22:30:00',
      wakeTime: '06:00',
    );

    final SleepLog row = await db.select(db.sleepLogs).getSingle();
    expect(row.id, id);
    expect(row.sleepDate, '2026-12-18');
    expect(row.bedtime, '22:30');
    expect(row.wakeTime, '06:00');
    expect(row.isDeleted, isFalse);

    final OutboxEntry entry = (await outbox.pending()).single;
    expect(entry.entity, 'sleep_log');
    expect(entry.op, 'upsert');
    expect(entry.entityId, id);
    final Map<String, Object?> payload =
        jsonDecode(entry.payloadJson) as Map<String, Object?>;
    expect(payload['sleep_date'], '2026-12-18');
    expect(payload['bedtime'], '22:30');
    expect(payload['wake_time'], '06:00');
  });

  test(
    'save pada tanggal yang sama mengubah catatan, bukan menambah',
    () async {
      final String first = await repo.save(
        sleepDate: '2026-12-18',
        bedtime: '22:30',
        wakeTime: '06:00',
      );
      final String second = await repo.save(
        sleepDate: '2026-12-18',
        bedtime: '23:00',
        wakeTime: '07:00',
      );

      expect(second, first);
      final SleepLog row = await db.select(db.sleepLogs).getSingle();
      expect(row.bedtime, '23:00');
      expect(row.wakeTime, '07:00');
      final OutboxEntry last = (await outbox.pending()).last;
      expect(last.entityId, first);
      expect(
        (jsonDecode(last.payloadJson) as Map<String, Object?>)['bedtime'],
        '23:00',
      );
    },
  );

  test('deleteByDate menandai hapus dan mengantre mutasi delete', () async {
    final String id = await repo.save(
      sleepDate: '2026-12-18',
      bedtime: '22:30',
      wakeTime: '06:00',
    );
    await repo.deleteByDate('2026-12-18');

    final SleepLog row = await db.select(db.sleepLogs).getSingle();
    expect(row.isDeleted, isTrue);
    final OutboxEntry last = (await outbox.pending()).last;
    expect(last.entityId, id);
    expect(last.op, 'delete');
    expect(await repo.watchAll().first, isEmpty);
  });

  test('deleteByDate tanpa catatan tidak melakukan apa-apa', () async {
    await repo.deleteByDate('2026-12-18');
    expect(await outbox.pending(), isEmpty);
  });

  test('watchByDate memberi catatan tanggal itu atau null', () async {
    expect(await repo.watchByDate('2026-12-18').first, isNull);
    await repo.save(
      sleepDate: '2026-12-18',
      bedtime: '22:30',
      wakeTime: '06:00',
    );
    expect((await repo.watchByDate('2026-12-18').first)?.bedtime, '22:30');
  });

  test(
    'nilai tidak valid dilempar sebagai ArgumentError, tanpa tulis',
    () async {
      for (final List<String> bad in <List<String>>[
        <String>['18-12-2026', '22:30', '06:00'],
        <String>['2026-12-18', '25:00', '06:00'],
        <String>['2026-12-18', '22:30', '22:30'],
        <String>['2026-12-18', '22:00', '22:30'],
      ]) {
        await expectLater(
          repo.save(sleepDate: bad[0], bedtime: bad[1], wakeTime: bad[2]),
          throwsArgumentError,
        );
      }
      expect(await db.select(db.sleepLogs).get(), isEmpty);
      expect(await outbox.pending(), isEmpty);
    },
  );

  test('antrean gagal: baris lokal ikut dibatalkan (RULE-P034)', () async {
    final SleepLogRepository failing = SleepLogRepository(
      db,
      _FailingOutbox(db, newId: () => 'x', clock: () => now),
      newId: () => 's-x',
      clock: () => now,
    );
    await expectLater(
      failing.save(
        sleepDate: '2026-12-18',
        bedtime: '22:30',
        wakeTime: '06:00',
      ),
      throwsStateError,
    );
    expect(await db.select(db.sleepLogs).get(), isEmpty);
  });
}
