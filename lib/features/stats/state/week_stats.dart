import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Ringkasan satu minggu (Senin s.d. Minggu) dari data lokal (FR-P033).
class WeekStats {
  const WeekStats({
    required this.perDay,
    required this.byCategory,
    required this.focusSeconds,
  });

  factory WeekStats.from({
    required DateTime monday,
    required List<Task> tasks,
    required List<FocusSession> focus,
  }) {
    final List<int> perDay = List<int>.filled(7, 0);
    final Map<String?, int> counts = <String?, int>{};
    for (final Task task in tasks) {
      final int? day = dayIndex(monday, task.completedAt);
      if (day == null || task.status != TaskStatus.done || task.isDeleted) {
        continue;
      }
      perDay[day]++;
      counts[task.categoryId] = (counts[task.categoryId] ?? 0) + 1;
    }
    int seconds = 0;
    for (final FocusSession session in focus) {
      if (dayIndex(monday, session.startedAt) != null) {
        seconds += session.actualSeconds;
      }
    }
    final List<MapEntry<String?, int>> sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return WeekStats(
      perDay: perDay,
      byCategory: sorted,
      focusSeconds: seconds,
    );
  }

  /// Jumlah tugas selesai, indeks 0 = Senin.
  final List<int> perDay;

  /// ID kategori (null = tanpa kategori) dan jumlahnya, terbanyak dulu.
  final List<MapEntry<String?, int>> byCategory;
  final int focusSeconds;

  int get done => perDay.fold(0, (a, b) => a + b);

  /// Indeks hari dengan tugas selesai terbanyak (bisa lebih dari satu bila
  /// sama banyak); kosong bila belum ada tugas selesai.
  List<int> get bestDays {
    final int top = perDay.fold(0, (a, b) => a > b ? a : b);
    if (top == 0) {
      return const <int>[];
    }
    return <int>[
      for (int i = 0; i < perDay.length; i++)
        if (perDay[i] == top) i,
    ];
  }

  static DateTime mondayOf(DateTime date) =>
      DateTime(date.year, date.month, date.day - (date.weekday - 1));

  /// Hari ke berapa (0 s.d. 6) cap waktu ISO berada, atau null bila di luar.
  static int? dayIndex(DateTime monday, String? iso) {
    final DateTime? local = DateTime.tryParse(iso ?? '')?.toLocal();
    if (local == null) {
      return null;
    }
    // Dibandingkan dalam UTC agar pergantian jam musim tidak menggeser hari.
    final int diff = DateTime.utc(local.year, local.month, local.day)
        .difference(DateTime.utc(monday.year, monday.month, monday.day))
        .inDays;
    return (diff >= 0 && diff < 7) ? diff : null;
  }
}
