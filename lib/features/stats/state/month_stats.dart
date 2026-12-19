import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/stats/state/week_stats.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Satu minggu (Senin s.d. Minggu) yang beririsan dengan bulan; hanya
/// kejadian di dalam bulan yang dihitung, jadi jumlah semua minggu sama
/// dengan jumlah bulan.
class MonthWeek {
  const MonthWeek({
    required this.monday,
    required this.done,
    required this.focusSeconds,
  });

  final DateTime monday;
  final int done;
  final int focusSeconds;

  DateTime get sunday => DateTime(monday.year, monday.month, monday.day + 6);
}

/// Ringkasan satu bulan kalender dari data lokal (mockup Statistik, Bulan
/// ini). Murni perhitungan; angka tidur dihitung `SleepStats`.
class MonthStats {
  const MonthStats({
    required this.month,
    required this.weeks,
    required this.doneDays,
    required this.byCategory,
    required this.focusSeconds,
    required this.longestFocusSeconds,
    required this.previousDone,
    required this.elapsedDays,
  });

  /// Dipakai untuk uji; [from] memetakan baris basis data ke sini.
  factory MonthStats.compute({
    required DateTime month,
    required DateTime now,
    required List<({DateTime day, String? categoryId})> done,
    required List<({DateTime day, int seconds})> focus,
  }) {
    final DateTime first = DateTime(month.year, month.month, 1);
    final DateTime last = DateTime(month.year, month.month + 1, 0);
    final DateTime firstMonday = WeekStats.mondayOf(first);
    final List<DateTime> mondays = <DateTime>[];
    for (
      DateTime m = firstMonday;
      !m.isAfter(last);
      m = DateTime(m.year, m.month, m.day + 7)
    ) {
      mondays.add(m);
    }
    final List<int> weekDone = List<int>.filled(mondays.length, 0);
    final List<int> weekFocus = List<int>.filled(mondays.length, 0);

    int weekOf(DateTime day) =>
        DateTime.utc(day.year, day.month, day.day)
            .difference(
              DateTime.utc(
                firstMonday.year,
                firstMonday.month,
                firstMonday.day,
              ),
            )
            .inDays ~/
        7;

    final Set<int> days = <int>{};
    final Map<String?, int> counts = <String?, int>{};
    int previous = 0;
    final DateTime prevMonth = DateTime(month.year, month.month - 1, 1);
    for (final e in done) {
      if (_sameMonth(e.day, month)) {
        weekDone[weekOf(e.day)]++;
        days.add(e.day.day);
        counts[e.categoryId] = (counts[e.categoryId] ?? 0) + 1;
      } else if (_sameMonth(e.day, prevMonth)) {
        previous++;
      }
    }
    int seconds = 0;
    int longest = 0;
    for (final e in focus) {
      if (!_sameMonth(e.day, month)) {
        continue;
      }
      weekFocus[weekOf(e.day)] += e.seconds;
      seconds += e.seconds;
      if (e.seconds > longest) {
        longest = e.seconds;
      }
    }
    final List<MapEntry<String?, int>> sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final int daysInMonth = last.day;
    final int nowKey = now.year * 12 + now.month;
    final int monthKey = month.year * 12 + month.month;
    final int elapsed = monthKey < nowKey
        ? daysInMonth
        : (monthKey == nowKey ? now.day : 0);

    return MonthStats(
      month: first,
      weeks: <MonthWeek>[
        for (int i = 0; i < mondays.length; i++)
          MonthWeek(
            monday: mondays[i],
            done: weekDone[i],
            focusSeconds: weekFocus[i],
          ),
      ],
      doneDays: days,
      byCategory: sorted,
      focusSeconds: seconds,
      longestFocusSeconds: longest,
      previousDone: previous,
      elapsedDays: elapsed,
    );
  }

  factory MonthStats.from({
    required DateTime month,
    required DateTime now,
    required List<Task> tasks,
    required List<FocusSession> focus,
  }) {
    DateTime? day(String? iso) {
      final DateTime? l = DateTime.tryParse(iso ?? '')?.toLocal();
      return l == null ? null : DateTime(l.year, l.month, l.day);
    }

    final List<({DateTime day, String? categoryId})> done =
        <({DateTime day, String? categoryId})>[];
    for (final Task t in tasks) {
      final DateTime? d = day(t.completedAt);
      if (d != null && t.status == TaskStatus.done && !t.isDeleted) {
        done.add((day: d, categoryId: t.categoryId));
      }
    }
    final List<({DateTime day, int seconds})> sessions =
        <({DateTime day, int seconds})>[];
    for (final FocusSession s in focus) {
      final DateTime? d = day(s.startedAt);
      if (d != null) {
        sessions.add((day: d, seconds: s.actualSeconds));
      }
    }
    return MonthStats.compute(
      month: month,
      now: now,
      done: done,
      focus: sessions,
    );
  }

  /// Tanggal 1 bulan yang diringkas.
  final DateTime month;
  final List<MonthWeek> weeks;

  /// Tanggal (1 s.d. 31) yang punya tugas selesai.
  final Set<int> doneDays;

  /// ID kategori (null = tanpa kategori) dan jumlahnya, terbanyak dulu.
  final List<MapEntry<String?, int>> byCategory;
  final int focusSeconds;
  final int longestFocusSeconds;

  /// Tugas selesai di bulan sebelumnya.
  final int previousDone;

  /// Hari yang sudah berjalan: tanggal hari ini bila bulan berjalan, seluruh
  /// bulan bila sudah lewat, 0 bila belum mulai.
  final int elapsedDays;

  int get done => weeks.fold(0, (a, w) => a + w.done);

  int get daysInMonth => DateTime(month.year, month.month + 1, 0).day;

  /// Indeks minggu dengan tugas selesai terbanyak (yang paling awal bila
  /// sama banyak), atau -1 bila belum ada tugas selesai.
  int get bestWeekIndex {
    int best = -1;
    int top = 0;
    for (int i = 0; i < weeks.length; i++) {
      if (weeks[i].done > top) {
        top = weeks[i].done;
        best = i;
      }
    }
    return best;
  }

  static bool _sameMonth(DateTime d, DateTime m) =>
      d.year == m.year && d.month == m.month;
}
