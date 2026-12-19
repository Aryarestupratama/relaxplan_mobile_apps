import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/floating_time.dart';

/// Pilihan pengguna pada dialog bentrok jam tidur yang dicatat (OQ-P117).
/// "Pilih jam lain" dan menutup dialog tidak dicatat: pengguna kembali ke
/// formulir dan belum memutuskan.
enum SleepConflictAction {
  shifted('shifted'),
  kept('kept');

  const SleepConflictAction(this.value);

  final String value;
}

/// Riwayat bentrok jam tidur, hanya lokal (TASK-P125). Tanpa antrean
/// sinkron: tidak ada yang dikirim ke server. Hanya tanggal dan pilihan
/// yang disimpan, tanpa data tugas (RULE-P040).
class SleepConflictRepository {
  SleepConflictRepository(
    this._db, {
    required this._newId,
    required this._clock,
  });

  final AppDatabase _db;
  final String Function() _newId;
  final DateTime Function() _clock;

  /// Mencatat satu pilihan pada tanggal lokal hari ini.
  Future<void> record(SleepConflictAction action) async {
    final DateTime now = _clock();
    await _db
        .into(_db.sleepConflicts)
        .insert(
          SleepConflictsCompanion.insert(
            id: _newId(),
            conflictDate: FloatingTime.formatDate(now),
            action: action.value,
            createdAt: now.toUtc().toIso8601String(),
          ),
        );
  }

  Stream<List<SleepConflictRecord>> watchAll() =>
      _db.select(_db.sleepConflicts).watch();
}

/// Hitungan riwayat bentrok per periode. Fungsi murni.
abstract final class SleepConflictStats {
  /// Jumlah catatan dengan tanggal dari [fromDate] sampai [toDate]
  /// (keduanya termasuk, `YYYY-MM-DD`).
  static int count(
    Iterable<SleepConflictRecord> records, {
    required String fromDate,
    required String toDate,
  }) {
    int total = 0;
    for (final SleepConflictRecord r in records) {
      if (r.conflictDate.compareTo(fromDate) >= 0 &&
          r.conflictDate.compareTo(toDate) <= 0) {
        total++;
      }
    }
    return total;
  }

  static int countWeek(Iterable<SleepConflictRecord> records, DateTime monday) {
    return count(
      records,
      fromDate: FloatingTime.formatDate(monday),
      toDate: FloatingTime.formatDate(
        DateTime(monday.year, monday.month, monday.day + 6),
      ),
    );
  }

  static int countMonth(Iterable<SleepConflictRecord> records, DateTime month) {
    return count(
      records,
      fromDate: FloatingTime.formatDate(DateTime(month.year, month.month, 1)),
      toDate: FloatingTime.formatDate(
        DateTime(month.year, month.month + 1, 0),
      ),
    );
  }
}
