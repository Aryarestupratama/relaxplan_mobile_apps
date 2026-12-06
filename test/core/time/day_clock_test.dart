import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/time/day_clock.dart';

void main() {
  const DayClock clock = DayClock(dayStartHour: 4);

  test('hari tampilan baru berganti pada jam awal hari', () {
    expect(clock.displayDate(DateTime(2026, 12, 7, 3, 59)), '2026-12-06');
    expect(clock.displayDate(DateTime(2026, 12, 7, 4)), '2026-12-07');
    expect(clock.displayDate(DateTime(2026, 12, 7, 23, 59)), '2026-12-07');
  });

  group('isOverdue', () {
    test('tanpa jam: terlewat setelah hari tenggat berakhir', () {
      expect(
        clock.isOverdue(dueDate: '2026-12-06', now: DateTime(2026, 12, 6, 23)),
        isFalse,
      );
      // Pukul 01.00 masih hari tampilan 6 Des.
      expect(
        clock.isOverdue(dueDate: '2026-12-06', now: DateTime(2026, 12, 7, 1)),
        isFalse,
      );
      expect(
        clock.isOverdue(dueDate: '2026-12-06', now: DateTime(2026, 12, 7, 4)),
        isTrue,
      );
    });

    test('dengan jam: terlewat setelah jam dinding lewat', () {
      expect(
        clock.isOverdue(
          dueDate: '2026-12-06',
          dueTime: '16:00',
          now: DateTime(2026, 12, 6, 15, 59),
        ),
        isFalse,
      );
      expect(
        clock.isOverdue(
          dueDate: '2026-12-06',
          dueTime: '16:00',
          now: DateTime(2026, 12, 6, 16, 1),
        ),
        isTrue,
      );
    });

    test('tanggal tak valid tidak dianggap terlewat', () {
      expect(
        clock.isOverdue(dueDate: 'rusak', now: DateTime(2026, 12, 6)),
        isFalse,
      );
    });
  });

  test('daysLate menghitung hari tampilan sejak tenggat', () {
    expect(
      clock.daysLate(dueDate: '2026-12-05', now: DateTime(2026, 12, 6, 10)),
      1,
    );
    expect(
      clock.daysLate(dueDate: '2026-12-06', now: DateTime(2026, 12, 6, 10)),
      0,
    );
    expect(
      clock.daysLate(dueDate: '2026-12-08', now: DateTime(2026, 12, 6, 10)),
      -2,
    );
  });
}
