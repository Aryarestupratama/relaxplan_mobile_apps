import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/stats/state/month_stats.dart';

({DateTime day, String? categoryId}) _done(int y, int m, int d, [String? c]) =>
    (day: DateTime(y, m, d), categoryId: c);

({DateTime day, int seconds}) _focus(int y, int m, int d, int seconds) =>
    (day: DateTime(y, m, d), seconds: seconds);

MonthStats _dec({
  required List<({DateTime day, String? categoryId})> done,
  List<({DateTime day, int seconds})> focus = const [],
}) => MonthStats.compute(
  month: DateTime(2026, 12, 1),
  now: DateTime(2026, 12, 15),
  done: done,
  focus: focus,
);

void main() {
  test('minggu Senin s.d. Minggu yang beririsan dengan bulan', () {
    final MonthStats s = _dec(done: const []);
    expect(s.weeks.length, 5);
    expect(s.weeks.first.monday, DateTime(2026, 11, 30));
    expect(s.weeks.last.monday, DateTime(2026, 12, 28));
    expect(s.weeks.last.sunday, DateTime(2027, 1, 3));
  });

  test('hanya kejadian di dalam bulan yang dihitung per minggu', () {
    final MonthStats s = _dec(
      done: <({DateTime day, String? categoryId})>[
        _done(2026, 11, 30), // bulan lain, tidak dihitung
        _done(2026, 12, 1),
        _done(2026, 12, 2),
        _done(2026, 12, 8),
        _done(2026, 12, 9),
        _done(2026, 12, 9),
        _done(2026, 12, 15),
      ],
    );
    expect(s.weeks.map((w) => w.done).toList(), <int>[2, 3, 1, 0, 0]);
    expect(s.done, 6);
    expect(s.doneDays, <int>{1, 2, 8, 9, 15});
    expect(s.bestWeekIndex, 1);
    expect(s.previousDone, 1);
  });

  test('bestWeekIndex -1 bila belum ada tugas selesai', () {
    expect(_dec(done: const []).bestWeekIndex, -1);
  });

  test('kategori diurutkan terbanyak dulu', () {
    final MonthStats s = _dec(
      done: <({DateTime day, String? categoryId})>[
        _done(2026, 12, 1, 'a'),
        _done(2026, 12, 2, 'b'),
        _done(2026, 12, 3, 'b'),
        _done(2026, 12, 4),
      ],
    );
    expect(s.byCategory.first.key, 'b');
    expect(s.byCategory.first.value, 2);
    expect(s.byCategory.length, 3);
  });

  test('fokus: total, per minggu, dan sesi terpanjang', () {
    final MonthStats s = _dec(
      done: const [],
      focus: <({DateTime day, int seconds})>[
        _focus(2026, 12, 2, 1500),
        _focus(2026, 12, 9, 2700),
        _focus(2026, 11, 20, 9999), // bulan lain
      ],
    );
    expect(s.focusSeconds, 4200);
    expect(s.longestFocusSeconds, 2700);
    expect(s.weeks[0].focusSeconds, 1500);
    expect(s.weeks[1].focusSeconds, 2700);
  });

  test('hari yang sudah berjalan: bulan ini, lalu, dan depan', () {
    int elapsed(DateTime month) => MonthStats.compute(
      month: month,
      now: DateTime(2026, 12, 15),
      done: const [],
      focus: const [],
    ).elapsedDays;
    expect(elapsed(DateTime(2026, 12, 1)), 15);
    expect(elapsed(DateTime(2026, 11, 1)), 30);
    expect(elapsed(DateTime(2027, 1, 1)), 0);
  });

  test('Januari: bulan sebelumnya adalah Desember tahun lalu', () {
    final MonthStats s = MonthStats.compute(
      month: DateTime(2027, 1, 1),
      now: DateTime(2027, 1, 10),
      done: <({DateTime day, String? categoryId})>[
        _done(2026, 12, 31),
        _done(2027, 1, 4),
      ],
      focus: const [],
    );
    expect(s.previousDone, 1);
    expect(s.done, 1);
  });
}
