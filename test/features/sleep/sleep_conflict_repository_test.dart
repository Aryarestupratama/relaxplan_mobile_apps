import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/sleep/data/sleep_conflict_repository.dart';

SleepConflictRecord _rec(String id, String date) => SleepConflictRecord(
  id: id,
  conflictDate: date,
  action: 'kept',
  createdAt: '2026-12-01T00:00:00.000Z',
);

void main() {
  late AppDatabase db;
  late SleepConflictRepository repo;
  int counter = 0;

  setUp(() {
    counter = 0;
    db = AppDatabase(NativeDatabase.memory());
    repo = SleepConflictRepository(
      db,
      newId: () => 'c-${++counter}',
      clock: () => DateTime(2026, 12, 18, 23, 30),
    );
  });
  tearDown(() => db.close());

  test('record menulis satu baris dengan tanggal lokal dan pilihan', () async {
    await repo.record(SleepConflictAction.shifted);
    await repo.record(SleepConflictAction.kept);

    final List<SleepConflictRecord> rows = await db
        .select(db.sleepConflicts)
        .get();
    expect(rows, hasLength(2));
    expect(rows.first.id, 'c-1');
    expect(rows.first.conflictDate, '2026-12-18');
    expect(rows.first.action, 'shifted');
    expect(rows.last.action, 'kept');
  });

  test('tidak menulis antrean sinkron (hanya lokal)', () async {
    await repo.record(SleepConflictAction.kept);
    expect(await db.select(db.outboxEntries).get(), isEmpty);
  });

  test('clearAllData ikut menghapus riwayat bentrok', () async {
    await repo.record(SleepConflictAction.kept);
    await db.clearAllData();
    expect(await db.select(db.sleepConflicts).get(), isEmpty);
  });

  test('count: batas tanggal termasuk, di luar rentang tidak dihitung', () {
    final List<SleepConflictRecord> rows = <SleepConflictRecord>[
      _rec('a', '2026-11-29'),
      _rec('b', '2026-11-30'),
      _rec('c', '2026-12-06'),
      _rec('d', '2026-12-07'),
    ];
    // Minggu Senin 30 Nov sampai Minggu 6 Des.
    expect(SleepConflictStats.countWeek(rows, DateTime(2026, 11, 30)), 2);
    // Bulan Desember hanya memuat 6 dan 7 Des.
    expect(SleepConflictStats.countMonth(rows, DateTime(2026, 12, 15)), 2);
    expect(SleepConflictStats.countMonth(rows, DateTime(2026, 1, 1)), 0);
  });
}
