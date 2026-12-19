import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/floating_time.dart';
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

  /// Ringkasan minggu yang dimulai [monday] (Senin sampai Minggu).
  static SleepSummary summarizeWeek(Iterable<SleepLog> logs, DateTime monday) {
    return summarize(
      logs,
      fromDate: FloatingTime.formatDate(monday),
      toDate: FloatingTime.formatDate(
        DateTime(monday.year, monday.month, monday.day + 6),
      ),
    );
  }

  /// Ringkasan bulan dari [month] (hanya tahun dan bulannya dipakai).
  static SleepSummary summarizeMonth(Iterable<SleepLog> logs, DateTime month) {
    return summarize(
      logs,
      fromDate: FloatingTime.formatDate(DateTime(month.year, month.month, 1)),
      toDate: FloatingTime.formatDate(DateTime(month.year, month.month + 1, 0)),
    );
  }

  /// Durasi (menit) tujuh hari dari [monday]; `null` untuk hari tanpa catatan.
  static List<int?> dailyMinutes(Iterable<SleepLog> logs, DateTime monday) {
    final Map<String, int> byDate = minutesByDate(logs);
    return <int?>[
      for (int i = 0; i < 7; i++)
        byDate[FloatingTime.formatDate(
          DateTime(monday.year, monday.month, monday.day + i),
        )],
    ];
  }

  /// Rata-rata durasi (menit) per minggu Senin sampai Minggu yang menyentuh
  /// bulan [month]; hanya tanggal di dalam bulan itu yang dihitung, dan
  /// `null` untuk minggu tanpa catatan.
  static List<int?> weeklyAverages(Iterable<SleepLog> logs, DateTime month) {
    final DateTime first = DateTime(month.year, month.month, 1);
    final DateTime last = DateTime(month.year, month.month + 1, 0);
    final DateTime start = DateTime.utc(
      first.year,
      first.month,
      first.day - (first.weekday - 1),
    );
    final int weeks =
        DateTime.utc(
              last.year,
              last.month,
              last.day,
            ).difference(start).inDays ~/
            7 +
        1;
    final List<int> totals = List<int>.filled(weeks, 0);
    final List<int> counts = List<int>.filled(weeks, 0);
    minutesByDate(logs).forEach((String date, int minutes) {
      final DateTime? day = FloatingTime.parseDate(date);
      if (day == null || day.year != month.year || day.month != month.month) {
        return;
      }
      final int index =
          DateTime.utc(day.year, day.month, day.day).difference(start).inDays ~/
          7;
      totals[index] += minutes;
      counts[index]++;
    });
    return <int?>[
      for (int i = 0; i < weeks; i++)
        counts[i] == 0 ? null : (totals[i] / counts[i]).round(),
    ];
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
