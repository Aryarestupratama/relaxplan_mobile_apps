import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/time/floating_time.dart';

void main() {
  test('formatDate dan formatTime memberi nol di depan', () {
    expect(FloatingTime.formatDate(DateTime(2026, 3, 5)), '2026-03-05');
    expect(FloatingTime.formatTime(9, 5), '09:05');
  });

  test('parseDate menerima tanggal valid dan menolak yang tidak ada', () {
    expect(FloatingTime.parseDate('2026-12-06'), DateTime(2026, 12, 6));
    expect(FloatingTime.parseDate('2026-02-31'), isNull);
    expect(FloatingTime.parseDate('06-12-2026'), isNull);
    expect(FloatingTime.parseDate(null), isNull);
  });

  test('parseTime menerima HH:mm dan menolak di luar rentang', () {
    expect(FloatingTime.parseTime('16:30'), (hour: 16, minute: 30));
    expect(FloatingTime.parseTime('24:00'), isNull);
    expect(FloatingTime.parseTime('16:60'), isNull);
    expect(FloatingTime.parseTime('16:00:00'), isNull);
    expect(FloatingTime.parseTime(null), isNull);
  });

  test('daysBetween menghitung selisih hari kalender', () {
    expect(FloatingTime.daysBetween('2026-12-06', '2026-12-09'), 3);
    expect(FloatingTime.daysBetween('2026-12-09', '2026-12-06'), -3);
    expect(FloatingTime.daysBetween('2026-12-31', '2027-01-01'), 1);
    expect(FloatingTime.daysBetween('x', '2026-12-06'), isNull);
  });

  _weekTests();
}

void _weekTests() {
  test('addDays menggeser hari kalender lintas bulan dan tahun', () {
    expect(
      FloatingTime.addDays(DateTime(2026, 12, 30), 3),
      DateTime(2027, 1, 2),
    );
    expect(
      FloatingTime.addDays(DateTime(2026, 3, 1), -1),
      DateTime(2026, 2, 28),
    );
    expect(
      FloatingTime.addDays(DateTime(2026, 12, 6), 0),
      DateTime(2026, 12, 6),
    );
  });

  test('weekStart memberi hari Senin pada minggu yang sama', () {
    // 2026-12-07 Senin, 2026-12-13 Minggu.
    expect(
      FloatingTime.weekStart(DateTime(2026, 12, 7)),
      DateTime(2026, 12, 7),
    );
    expect(
      FloatingTime.weekStart(DateTime(2026, 12, 10)),
      DateTime(2026, 12, 7),
    );
    expect(
      FloatingTime.weekStart(DateTime(2026, 12, 13)),
      DateTime(2026, 12, 7),
    );
    expect(
      FloatingTime.weekStart(DateTime(2027, 1, 1)),
      DateTime(2026, 12, 28),
    );
  });
}
