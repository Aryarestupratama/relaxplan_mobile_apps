import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/stats/state/week_stats.dart';

WeekStats _stats(List<int> perDay) => WeekStats(
      perDay: perDay,
      byCategory: const [],
      focusSeconds: 0,
    );

void main() {
  test('bestDays kosong bila belum ada tugas selesai', () {
    expect(_stats(<int>[0, 0, 0, 0, 0, 0, 0]).bestDays, isEmpty);
  });

  test('bestDays satu hari terbanyak', () {
    expect(_stats(<int>[1, 4, 2, 0, 0, 0, 0]).bestDays, <int>[1]);
  });

  test('bestDays memuat semua hari yang sama banyak', () {
    expect(_stats(<int>[3, 1, 3, 0, 0, 0, 0]).bestDays, <int>[0, 2]);
  });
}
