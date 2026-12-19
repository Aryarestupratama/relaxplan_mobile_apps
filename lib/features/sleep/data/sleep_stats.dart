import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/sleep/data/sleep_log_values.dart';

/// Ringkasan catatan tidur untuk Statistik dan Rekap (FR-P033, FR-P035).
/// Hanya menghitung yang dicatat: malam tanpa catatan tidak dihitung dan
/// tidak ditandai (RULE-P046). Tanpa catatan, nilai `null` (tampil "–").
class SleepSummary {
  const SleepSummary({
    required this.nights,
    this.averageMinutes,
    this.averageBedtimeMinute,
    this.averageWakeMinute,
  });

  /// Tanpa catatan sama sekali.
  static const SleepSummary empty = SleepSummary(nights: 0);

  /// Jumlah tanggal yang dicatat.
  final int nights;

  /// Rata-rata durasi tidur (menit).
  final int? averageMinutes;

  /// Menit sejak 00:00 (0..1439).
  final int? averageBedtimeMinute;
  final int? averageWakeMinute;
}

abstract final class SleepStats {
  /// Satu catatan per tanggal: bila ada beberapa baris hidup untuk tanggal
  /// yang sama (dua perangkat), yang `updatedAt`-nya terbaru dipakai. Urutan
  /// hasil: tanggal terbaru dulu.
  static List<SleepLog> collapseByDate(Iterable<SleepLog> logs) {
    final Map<String, SleepLog> best = <String, SleepLog>{};
    for (final SleepLog log in logs) {
      if (log.isDeleted) {
        continue;
      }
      final SleepLog? current = best[log.sleepDate];
      if (current == null ||
          log.updatedAt.compareTo(current.updatedAt) > 0 ||
          (log.updatedAt == current.updatedAt &&
              log.id.compareTo(current.id) > 0)) {
        best[log.sleepDate] = log;
      }
    }
    return best.values.toList()
      ..sort((a, b) => b.sleepDate.compareTo(a.sleepDate));
  }

  /// Durasi (menit) per tanggal bangun, untuk grafik batang. Baris dengan
  /// jam tidak valid dilewati.
  static Map<String, int> minutesByDate(Iterable<SleepLog> logs) {
    final Map<String, int> result = <String, int>{};
    for (final SleepLog log in collapseByDate(logs)) {
      final int? minutes = SleepLogValues.durationMinutes(
        log.bedtime,
        log.wakeTime,
      );
      if (minutes != null) {
        result[log.sleepDate] = minutes;
      }
    }
    return result;
  }

  /// Ringkasan tanggal bangun dari [fromDate] sampai [toDate] (keduanya
  /// termasuk, `YYYY-MM-DD`).
  static SleepSummary summarize(
    Iterable<SleepLog> logs, {
    required String fromDate,
    required String toDate,
  }) {
    int count = 0;
    int totalMinutes = 0;
    final List<int> bedtimes = <int>[];
    final List<int> wakes = <int>[];
    for (final SleepLog log in collapseByDate(logs)) {
      if (log.sleepDate.compareTo(fromDate) < 0 ||
          log.sleepDate.compareTo(toDate) > 0) {
        continue;
      }
      final int? minutes = SleepLogValues.durationMinutes(
        log.bedtime,
        log.wakeTime,
      );
      final int? bed = SleepLogValues.minutesOfDay(log.bedtime);
      final int? wake = SleepLogValues.minutesOfDay(log.wakeTime);
      if (minutes == null || bed == null || wake == null) {
        continue;
      }
      count++;
      totalMinutes += minutes;
      bedtimes.add(bed);
      wakes.add(wake);
    }
    if (count == 0) {
      return SleepSummary.empty;
    }
    return SleepSummary(
      nights: count,
      averageMinutes: (totalMinutes / count).round(),
      averageBedtimeMinute: _averageBedtime(bedtimes),
      averageWakeMinute: _average(wakes) % 1440,
    );
  }

  static int _average(List<int> values) =>
      (values.reduce((a, b) => a + b) / values.length).round();

  /// Jam tidur sebelum tengah hari dianggap setelah tengah malam (00:30
  /// dihitung 24:30) agar rata-rata 23:30 dan 00:30 menjadi 00:00, bukan
  /// 12:00.
  static int _averageBedtime(List<int> bedtimes) {
    final List<int> shifted = <int>[
      for (final int minute in bedtimes) minute < 720 ? minute + 1440 : minute,
    ];
    return _average(shifted) % 1440;
  }
}
