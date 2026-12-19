import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/sleep/data/sleep_stats.dart';

SleepLog _log(
  String id,
  String date,
  String bed,
  String wake, {
  String updatedAt = '2026-12-18T00:00:00.000Z',
  bool deleted = false,
}) => SleepLog(
  id: id,
  sleepDate: date,
  bedtime: bed,
  wakeTime: wake,
  createdAt: updatedAt,
  updatedAt: updatedAt,
  isDeleted: deleted,
);

void main() {
  group('collapseByDate', () {
    test('baris kembar pada tanggal yang sama: updatedAt terbaru menang', () {
      final List<SleepLog> result = SleepStats.collapseByDate(<SleepLog>[
        _log(
          'a',
          '2026-12-17',
          '22:00',
          '06:00',
          updatedAt: '2026-12-17T01:00:00.000Z',
        ),
        _log(
          'b',
          '2026-12-17',
          '23:00',
          '07:00',
          updatedAt: '2026-12-17T02:00:00.000Z',
        ),
      ]);
      expect(result.single.id, 'b');
    });

    test('baris terhapus dilewati; urutan tanggal terbaru dulu', () {
      final List<SleepLog> result = SleepStats.collapseByDate(<SleepLog>[
        _log('a', '2026-12-15', '22:00', '06:00'),
        _log('b', '2026-12-17', '22:00', '06:00'),
        _log('c', '2026-12-16', '22:00', '06:00', deleted: true),
      ]);
      expect(result.map((SleepLog l) => l.id), <String>['b', 'a']);
    });
  });

  group('summarize', () {
    test('tanpa catatan: nilai kosong, bukan nol', () {
      final SleepSummary summary = SleepStats.summarize(
        const <SleepLog>[],
        fromDate: '2026-12-14',
        toDate: '2026-12-20',
      );
      expect(summary.nights, 0);
      expect(summary.averageMinutes, isNull);
      expect(summary.averageBedtimeMinute, isNull);
      expect(summary.averageWakeMinute, isNull);
    });

    test('rata-rata durasi, jam tidur lewat tengah malam, dan jam bangun', () {
      final SleepSummary summary = SleepStats.summarize(
        <SleepLog>[
          _log('a', '2026-12-14', '23:30', '06:30'),
          _log('b', '2026-12-15', '00:30', '07:30'),
        ],
        fromDate: '2026-12-14',
        toDate: '2026-12-20',
      );
      expect(summary.nights, 2);
      expect(summary.averageMinutes, 420);
      expect(summary.averageBedtimeMinute, 0);
      expect(summary.averageWakeMinute, 420);
    });

    test('hanya tanggal di dalam rentang (batas termasuk)', () {
      final SleepSummary summary = SleepStats.summarize(
        <SleepLog>[
          _log('a', '2026-12-13', '22:00', '06:00'),
          _log('b', '2026-12-14', '22:00', '06:00'),
          _log('c', '2026-12-20', '22:00', '04:00'),
          _log('d', '2026-12-21', '22:00', '06:00'),
        ],
        fromDate: '2026-12-14',
        toDate: '2026-12-20',
      );
      expect(summary.nights, 2);
      expect(summary.averageMinutes, 420);
    });
  });

  test('minutesByDate melewati jam yang tidak valid', () {
    final Map<String, int> result = SleepStats.minutesByDate(<SleepLog>[
      _log('a', '2026-12-14', '22:00', '06:00'),
      _log('b', '2026-12-15', '22:00', '22:00'),
    ]);
    expect(result, <String, int>{'2026-12-14': 480});
  });
}
