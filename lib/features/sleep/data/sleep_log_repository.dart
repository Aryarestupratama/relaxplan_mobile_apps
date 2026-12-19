import 'package:drift/drift.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/sleep/data/sleep_log_sync_mapper.dart';
import 'package:relaxplan/features/sleep/data/sleep_log_values.dart';
import 'package:relaxplan/features/sleep/data/sleep_stats.dart';

/// Pintu tulis catatan tidur manual (FR-P035, RULE-P034). Setiap tulis
/// menulis baris lokal dan baris `outbox` dalam satu transaksi.
///
/// Satu catatan per tanggal bangun: [save] pada tanggal yang sudah ada
/// mengubah catatan itu, bukan membuat baris kedua.
class SleepLogRepository {
  SleepLogRepository(
    this._db,
    this._outbox, {
    required this._newId,
    required this._clock,
  });

  final AppDatabase _db;
  final Outbox _outbox;
  final String Function() _newId;
  final DateTime Function() _clock;

  /// Mencatat atau mengubah tidur pada [sleepDate] (tanggal bangun,
  /// `YYYY-MM-DD`) dan mengembalikan ID catatannya. Jam `HH:mm` atau
  /// `HH:mm:ss` disimpan sebagai `HH:mm`.
  ///
  /// Nilai yang tidak valid (format, atau durasi di luar 1..16 jam) adalah
  /// kesalahan program karena UI sudah memeriksanya; dilempar sebagai
  /// [ArgumentError].
  Future<String> save({
    required String sleepDate,
    required String bedtime,
    required String wakeTime,
  }) async {
    if (!SleepLogValues.isDate(sleepDate)) {
      throw ArgumentError.value(sleepDate, 'sleepDate');
    }
    final String? bed = SleepLogValues.normalizeTime(bedtime);
    final String? wake = SleepLogValues.normalizeTime(wakeTime);
    if (bed == null || wake == null) {
      throw ArgumentError('Jam tidak valid');
    }
    if (!SleepLogValues.isValidDuration(bed, wake)) {
      throw ArgumentError('Durasi tidur di luar batas');
    }
    return _db.transaction(() async {
      final String now = _clock().toUtc().toIso8601String();
      final List<SleepLog> same = await _liveOn(sleepDate);
      final String id;
      if (same.isEmpty) {
        id = _newId();
        await _db
            .into(_db.sleepLogs)
            .insert(
              SleepLogsCompanion.insert(
                id: id,
                sleepDate: sleepDate,
                bedtime: bed,
                wakeTime: wake,
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        id = SleepStats.collapseByDate(same).single.id;
        await (_db.update(_db.sleepLogs)..where((s) => s.id.equals(id))).write(
          SleepLogsCompanion(
            bedtime: Value(bed),
            wakeTime: Value(wake),
            updatedAt: Value(now),
          ),
        );
      }
      await _enqueue(id, SyncOp.upsert);
      return id;
    });
  }

  /// Menghapus catatan tidur pada [sleepDate], termasuk baris kembar dari
  /// perangkat lain, supaya tidak muncul lagi. Tanpa catatan, tidak
  /// melakukan apa-apa.
  Future<void> deleteByDate(String sleepDate) {
    return _db.transaction(() async {
      final String now = _clock().toUtc().toIso8601String();
      for (final SleepLog log in await _liveOn(sleepDate)) {
        await (_db.update(
          _db.sleepLogs,
        )..where((s) => s.id.equals(log.id))).write(
          SleepLogsCompanion(
            isDeleted: const Value(true),
            updatedAt: Value(now),
          ),
        );
        await _enqueue(log.id, SyncOp.delete);
      }
    });
  }

  /// Semua catatan, satu per tanggal, tanggal terbaru dulu.
  Stream<List<SleepLog>> watchAll() {
    return (_db.select(_db.sleepLogs)..where((s) => s.isDeleted.equals(false)))
        .watch()
        .map(SleepStats.collapseByDate);
  }

  /// Catatan pada [sleepDate], atau `null`.
  Stream<SleepLog?> watchByDate(String sleepDate) {
    return watchAll().map((List<SleepLog> logs) {
      for (final SleepLog log in logs) {
        if (log.sleepDate == sleepDate) {
          return log;
        }
      }
      return null;
    });
  }

  Future<List<SleepLog>> _liveOn(String sleepDate) {
    return (_db.select(_db.sleepLogs)..where(
          (s) => s.sleepDate.equals(sleepDate) & s.isDeleted.equals(false),
        ))
        .get();
  }

  Future<void> _enqueue(String id, SyncOp op) async {
    final SleepLog row = await (_db.select(
      _db.sleepLogs,
    )..where((s) => s.id.equals(id))).getSingle();
    await _outbox.enqueue(
      entity: SyncEntity.sleepLog,
      op: op,
      entityId: id,
      data: op == SyncOp.delete ? null : sleepLogSyncData(row),
    );
  }
}
