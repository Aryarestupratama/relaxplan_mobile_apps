import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/stats/state/focus_stats.dart';

FocusSession _session(String start, int seconds, {String? taskId}) =>
    FocusSession(
      id: 's-$start',
      taskId: taskId,
      kind: 'focus',
      plannedSeconds: seconds,
      actualSeconds: seconds,
      startedAt: start,
      endedAt: start,
      completed: true,
      createdAt: start,
      updatedAt: start,
      isDeleted: false,
    );

void main() {
  // Minggu Senin 30 Nov sampai Minggu 6 Des 2026 (waktu lokal).
  final DateTime monday = DateTime(2026, 11, 30);

  test('minggu: total, rata-rata, hari, jendela jam, dan tugas', () {
    final FocusStats stats = FocusStats.week(
      monday: monday,
      focus: <FocusSession>[
        _session('2026-11-30T09:30:00', 2700, taskId: 'a'),
        _session('2026-12-01T10:00:00', 3600, taskId: 'a'),
        _session('2026-12-01T14:00:00', 1800, taskId: 'b'),
        // Sebelum 06.00: tidak masuk jendela jam mana pun.
        _session('2026-12-03T05:00:00', 600),
        // Di luar minggu.
        _session('2026-12-07T09:00:00', 900, taskId: 'a'),
      ],
    );

    expect(stats.totalSeconds, 8700);
    expect(stats.sessionCount, 4);
    expect(stats.averageMinutes, 36);
    expect(stats.perBucket, <int>[2700, 5400, 0, 600, 0, 0, 0]);
    expect(stats.bestBucket, 1);
    expect(stats.perWindow, <int>[0, 6300, 1800, 0, 0, 0]);
    expect(stats.bestWindow, 1);
    expect(stats.perTask.map((e) => '${e.key}:${e.value}').toList(), <String>[
      'a:6300',
      'b:1800',
    ]);
  });

  test('tanpa sesi: nol, tanpa hari atau jendela terbaik', () {
    final FocusStats stats = FocusStats.week(
      monday: monday,
      focus: const <FocusSession>[],
    );

    expect(stats.totalSeconds, 0);
    expect(stats.sessionCount, 0);
    expect(stats.averageMinutes, 0);
    expect(stats.bestBucket, -1);
    expect(stats.bestWindow, -1);
    expect(stats.perTask, isEmpty);
  });

  test('bulan: kolom per minggu dan hanya sesi di dalam bulan', () {
    final FocusStats stats = FocusStats.month(
      month: DateTime(2026, 12, 1),
      focus: <FocusSession>[
        // 30 Nov: minggu pertama kolom tetapi di luar bulan.
        _session('2026-11-30T09:00:00', 2700),
        _session('2026-12-01T09:00:00', 600),
        _session('2026-12-09T20:00:00', 1200),
        _session('2026-12-31T23:30:00', 300),
      ],
    );

    expect(stats.perBucket, <int>[600, 1200, 0, 0, 300]);
    expect(stats.totalSeconds, 2100);
    expect(stats.sessionCount, 3);
    expect(stats.bestBucket, 1);
    // 20.00 masuk 18-21; 23.30 masuk 21-24.
    expect(stats.perWindow, <int>[0, 600, 0, 0, 1200, 300]);
  });
}
