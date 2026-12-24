import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';

/// Nama hari untuk pemilih "Hari yang dilewati"; indeks 0 adalah Senin
/// (nomor hari ISO 1).
abstract final class SplitLabels {
  static const List<String> shortDays = <String>[
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> fullDays = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  /// Lama tunggu dalam kata-kata: detik, menit, atau jam (dibulatkan ke
  /// satuan terdekat, paling sedikit 1). Dipakai untuk `Retry-After`.
  static String wait(Duration duration) {
    final int seconds = duration.inSeconds < 1 ? 1 : duration.inSeconds;
    if (seconds < 60) {
      return '$seconds detik';
    }
    final int minutes = (seconds / 60).ceil();
    if (minutes < 60) {
      return '$minutes menit';
    }
    final int hours = (minutes / 60).round();
    return '$hours jam';
  }

  /// Lama dalam jam desimal berkoma untuk perkiraan kasar: "2 jam",
  /// "2,5 jam", atau "45 mnt" bila kurang dari satu jam.
  static String approx(int minutes) {
    if (minutes < 60) {
      return '$minutes mnt';
    }
    final int tenths = (minutes * 10 / 60).round();
    final int whole = tenths ~/ 10;
    final int rest = tenths % 10;
    return rest == 0 ? '$whole jam' : '$whole,$rest jam';
  }

  /// Waktu per hari di formulir: "1,5 jam" untuk kelipatan setengah jam,
  /// selain itu "30 mnt" atau "1 jam 15 mnt".
  static String perDay(int minutes) => minutes >= 60 && minutes % 30 == 0
      ? approx(minutes)
      : TaskLabels.estimate(minutes);

  /// Rentang tanggal ringkas: "15–19 Des" (bulan sama), "28 Des – 3 Jan",
  /// atau satu tanggal bila [end] kosong atau sama dengan [start].
  static String dateRange(String start, String? end) {
    final DateTime? s = FloatingTime.parseDate(start);
    final DateTime? e = end == null ? null : FloatingTime.parseDate(end);
    if (end == null || end == start || s == null || e == null) {
      return TaskLabels.dayMonth(start);
    }
    if (s.year == e.year && s.month == e.month) {
      return '${s.day}–${TaskLabels.dayMonth(end)}';
    }
    return '${TaskLabels.dayMonth(start)} – ${TaskLabels.dayMonth(end)}';
  }

  /// Perkiraan di kartu hari, mis. "± 2,5 jam".
  static String approxPrefixed(int minutes) => '± ${approx(minutes)}';
}
