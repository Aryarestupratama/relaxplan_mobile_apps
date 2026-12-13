import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/sleep_window.dart';
import 'package:relaxplan/features/schedule/state/month_model.dart';

import '../tasks/task_fixtures.dart';

void main() {
  test('Desember 2026: lima minggu, Senin dulu, pengisi bukan bulan ini', () {
    final MonthData data = MonthData.from(
      tasks: const <Task>[],
      selected: DateTime(2026, 12, 15, 13, 30),
    );

    expect(data.month, DateTime(2026, 12, 1));
    expect(data.selected, DateTime(2026, 12, 15));
    expect(data.weeks.length, 5);
    for (final List<MonthDay> week in data.weeks) {
      expect(week.length, 7);
      expect(week.first.date.weekday, DateTime.monday);
    }
    // 1 Desember 2026 adalah Selasa: sel pertama (30 Nov) pengisi.
    expect(data.weeks.first.first.dateText, '2026-11-30');
    expect(data.weeks.first.first.inMonth, isFalse);
    expect(data.weeks.first[1].dateText, '2026-12-01');
    expect(data.weeks.first[1].inMonth, isTrue);
    // Minggu terakhir berakhir 3 Januari 2027.
    expect(data.weeks.last.last.dateText, '2027-01-03');
    expect(data.weeks.last.last.inMonth, isFalse);
    expect(data.weeks.last[3].dateText, '2026-12-31');
    expect(data.weeks.last[3].inMonth, isTrue);
  });

  test('bulan yang pas empat minggu dan bulan enam minggu', () {
    final MonthData feb = MonthData.from(
      tasks: const <Task>[],
      selected: DateTime(2027, 2, 10),
    );
    expect(feb.weeks.length, 4);
    expect(feb.weeks.every((w) => w.every((d) => d.inMonth)), isTrue);

    // 1 Agustus 2026 adalah Sabtu dan bulan itu 31 hari.
    final MonthData aug = MonthData.from(
      tasks: const <Task>[],
      selected: DateTime(2026, 8, 20),
    );
    expect(aug.weeks.length, 6);
    expect(aug.weeks.first.first.dateText, '2026-07-27');
    expect(aug.weeks.last.first.dateText, '2026-08-31');
  });

  test('jumlah tugas per tanggal menghitung semua status', () {
    final MonthData data = MonthData.from(
      tasks: <Task>[
        makeTask(id: 'a', dueDate: '2026-12-07'),
        makeTask(id: 'b', dueDate: '2026-12-07', status: 2),
        makeTask(id: 'c', dueDate: '2026-12-09'),
        makeTask(id: 'd'),
      ],
      selected: DateTime(2026, 12, 7),
    );
    MonthDay day(String text) => data.weeks
        .expand((List<MonthDay> w) => w)
        .firstWhere((MonthDay d) => d.dateText == text);
    expect(day('2026-12-07').taskCount, 2);
    expect(day('2026-12-09').taskCount, 1);
    expect(day('2026-12-08').taskCount, 0);
  });

  test('hari dengan blok bertumpuk ditandai bentrok', () {
    final MonthData data = MonthData.from(
      tasks: <Task>[
        makeTask(
          id: 'a',
          dueDate: '2026-12-07',
          startTime: '09:00',
          endTime: '10:00',
        ),
        makeTask(
          id: 'b',
          dueDate: '2026-12-07',
          startTime: '09:30',
          endTime: '10:30',
        ),
        makeTask(
          id: 'c',
          dueDate: '2026-12-08',
          startTime: '09:00',
          endTime: '10:00',
        ),
        makeTask(
          id: 'd',
          dueDate: '2026-12-08',
          startTime: '10:00',
          endTime: '11:00',
        ),
      ],
      selected: DateTime(2026, 12, 7),
    );
    MonthDay day(String text) => data.weeks
        .expand((List<MonthDay> w) => w)
        .firstWhere((MonthDay d) => d.dateText == text);
    expect(day('2026-12-07').hasConflict, isTrue);
    // Hanya bersentuhan.
    expect(day('2026-12-08').hasConflict, isFalse);
    expect(data.agenda.hasConflict, isTrue);
  });

  test('agenda mengikuti hari terpilih', () {
    final MonthData data = MonthData.from(
      tasks: <Task>[
        makeTask(id: 'a', dueDate: '2026-12-07'),
        makeTask(id: 'b', dueDate: '2026-12-20'),
      ],
      selected: DateTime(2026, 12, 20),
    );
    expect(data.agenda.date, '2026-12-20');
    expect(data.agenda.untimed.single.id, 'b');
  });

  test('tugas di tanggal pengisi tidak ditandai bentrok', () {
    final MonthData data = MonthData.from(
      tasks: <Task>[
        makeTask(
          id: 'a',
          dueDate: '2026-11-30',
          startTime: '09:00',
          endTime: '10:00',
        ),
        makeTask(
          id: 'b',
          dueDate: '2026-11-30',
          startTime: '09:30',
          endTime: '10:30',
        ),
      ],
      selected: DateTime(2026, 12, 7),
    );
    final MonthDay filler = data.weeks.first.first;
    expect(filler.inMonth, isFalse);
    expect(filler.hasConflict, isFalse);
  });

  test('jendela tidur menandai agenda hari terpilih, bukan sel kisi', () {
    final MonthData data = MonthData.from(
      tasks: <Task>[
        makeTask(id: 'n', dueDate: '2026-12-07', startTime: '22:00'),
      ],
      selected: DateTime(2026, 12, 7),
      sleep: SleepWindow.from(bedtime: '21:00', targetMinutes: 480),
    );
    expect(data.agenda.pastBedtimeIds, <String>{'n'});
    final MonthDay cell = data.weeks
        .expand((List<MonthDay> row) => row)
        .firstWhere((MonthDay d) => d.dateText == '2026-12-07');
    // Sel kisi hanya menandai bentrok antarblok (CMP-P28).
    expect(cell.hasConflict, isFalse);
  });
}
