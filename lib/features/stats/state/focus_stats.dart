import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/stats/state/week_stats.dart';

/// Jendela jam fokus (mockup Waktu fokus): enam jendela tiga jam dari 06.00
/// sampai 24.00. Sesi yang mulai antara 00.00 dan 06.00 tidak masuk jendela
/// mana pun (OQ-P114).
const List<int> focusWindowStarts = <int>[6, 9, 12, 15, 18, 21];

/// Rincian waktu fokus untuk satu minggu atau satu bulan dari data lokal
/// (FR-P033). Murni perhitungan; hanya sesi berjenis fokus yang diberikan.
class FocusStats {
  const FocusStats({
    required this.totalSeconds,
    required this.sessionCount,
    required this.perBucket,
    required this.perWindow,
    required this.perTask,
  });

  /// Dipakai untuk uji; [from] memetakan baris basis data ke sini.
  ///
  /// [first] dan [last] membatasi tanggal yang dihitung (keduanya masuk).
  /// [anchor] adalah hari pertama kolom pertama grafik; tiap kolom selebar
  /// [bucketDays] hari (1 untuk minggu, 7 untuk bulan) dan ada
  /// [bucketCount] kolom.
  factory FocusStats.compute({
    required DateTime first,
    required DateTime last,
    required DateTime anchor,
    required int bucketDays,
    required int bucketCount,
    required List<({DateTime start, int seconds, String? taskId})> sessions,
  }) {
    final List<int> buckets = List<int>.filled(bucketCount, 0);
    final List<int> windows = List<int>.filled(focusWindowStarts.length, 0);
    final Map<String, int> tasks = <String, int>{};
    int total = 0;
    int count = 0;
    final DateTime firstDay = DateTime.utc(first.year, first.month, first.day);
    final DateTime lastDay = DateTime.utc(last.year, last.month, last.day);
    final DateTime anchorDay = DateTime.utc(
      anchor.year,
      anchor.month,
      anchor.day,
    );

    for (final s in sessions) {
      final DateTime day = DateTime.utc(
        s.start.year,
        s.start.month,
        s.start.day,
      );
      if (day.isBefore(firstDay) || day.isAfter(lastDay)) {
        continue;
      }
      final int bucket = day.difference(anchorDay).inDays ~/ bucketDays;
      if (bucket < 0 || bucket >= bucketCount) {
        continue;
      }
      buckets[bucket] += s.seconds;
      total += s.seconds;
      count++;
      final int window = focusWindowStarts.lastIndexWhere(
        (int h) => s.start.hour >= h,
      );
      if (window >= 0) {
        windows[window] += s.seconds;
      }
      final String? id = s.taskId;
      if (id != null) {
        tasks[id] = (tasks[id] ?? 0) + s.seconds;
      }
    }
    final List<MapEntry<String, int>> sorted = tasks.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return FocusStats(
      totalSeconds: total,
      sessionCount: count,
      perBucket: buckets,
      perWindow: windows,
      perTask: sorted,
    );
  }

  /// Rincian satu minggu (Senin s.d. Minggu), kolom = hari.
  factory FocusStats.week({
    required DateTime monday,
    required List<FocusSession> focus,
  }) {
    return FocusStats.compute(
      first: monday,
      last: DateTime(monday.year, monday.month, monday.day + 6),
      anchor: monday,
      bucketDays: 1,
      bucketCount: 7,
      sessions: _rows(focus),
    );
  }

  /// Rincian satu bulan kalender, kolom = minggu (Senin s.d. Minggu) yang
  /// beririsan dengan bulan; hanya sesi di dalam bulan yang dihitung.
  factory FocusStats.month({
    required DateTime month,
    required List<FocusSession> focus,
  }) {
    final DateTime first = DateTime(month.year, month.month, 1);
    final DateTime last = DateTime(month.year, month.month + 1, 0);
    final DateTime firstMonday = WeekStats.mondayOf(first);
    final int days = DateTime.utc(last.year, last.month, last.day)
        .difference(
          DateTime.utc(firstMonday.year, firstMonday.month, firstMonday.day),
        )
        .inDays;
    return FocusStats.compute(
      first: first,
      last: last,
      anchor: firstMonday,
      bucketDays: 7,
      bucketCount: days ~/ 7 + 1,
      sessions: _rows(focus),
    );
  }

  static List<({DateTime start, int seconds, String? taskId})> _rows(
    List<FocusSession> focus,
  ) {
    final List<({DateTime start, int seconds, String? taskId})> rows =
        <({DateTime start, int seconds, String? taskId})>[];
    for (final FocusSession s in focus) {
      final DateTime? start = DateTime.tryParse(s.startedAt)?.toLocal();
      if (start != null) {
        rows.add((start: start, seconds: s.actualSeconds, taskId: s.taskId));
      }
    }
    return rows;
  }

  final int totalSeconds;
  final int sessionCount;

  /// Detik fokus per kolom grafik (hari pada minggu, minggu pada bulan).
  final List<int> perBucket;

  /// Detik fokus per jendela jam, searah [focusWindowStarts].
  final List<int> perWindow;

  /// ID tugas dan detiknya, terbanyak dulu; sesi tanpa tugas tidak masuk.
  final List<MapEntry<String, int>> perTask;

  /// Rata-rata menit per sesi, dibulatkan; 0 bila belum ada sesi.
  int get averageMinutes =>
      sessionCount == 0 ? 0 : (totalSeconds / sessionCount / 60).round();

  /// Indeks kolom dengan fokus terbanyak (yang paling awal bila sama),
  /// atau -1 bila belum ada fokus.
  int get bestBucket => _best(perBucket);

  /// Indeks jendela jam dengan fokus terbanyak (yang paling awal bila sama),
  /// atau -1 bila belum ada fokus di jendela mana pun.
  int get bestWindow => _best(perWindow);

  static int _best(List<int> values) {
    int best = -1;
    int top = 0;
    for (int i = 0; i < values.length; i++) {
      if (values[i] > top) {
        top = values[i];
        best = i;
      }
    }
    return best;
  }
}
