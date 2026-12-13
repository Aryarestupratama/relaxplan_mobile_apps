import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/sleep_window.dart';
import 'package:relaxplan/features/schedule/state/week_model.dart';

import '../tasks/task_fixtures.dart';

void main() {
  test('tujuh hari Senin sampai Minggu pada minggu hari terpilih', () {
    // 2026-12-10 hari Kamis; minggunya 7 sampai 13 Desember.
    final WeekData week = WeekData.from(
      tasks: <Task>[],
      selected: DateTime(2026, 12, 10, 15, 30),
    );
    expect(week.days, hasLength(7));
    expect(week.days.first.dateText, '2026-12-07');
    expect(week.days.last.dateText, '2026-12-13');
    expect(week.days.first.date.weekday, DateTime.monday);
    expect(week.days.last.date.weekday, DateTime.sunday);
    expect(week.selected, DateTime(2026, 12, 10));
  });

  test('minggu yang melintasi akhir tahun', () {
    final WeekData week = WeekData.from(
      tasks: <Task>[],
      selected: DateTime(2027, 1, 1),
    );
    expect(week.days.first.dateText, '2026-12-28');
    expect(week.days.last.dateText, '2027-01-03');
  });

  test('jumlah tugas per hari dan agenda hari terpilih', () {
    final WeekData week = WeekData.from(
      tasks: <Task>[
        makeTask(id: 'a', dueDate: '2026-12-07'),
        makeTask(id: 'b', dueDate: '2026-12-07', startTime: '09:00'),
        makeTask(id: 'c', dueDate: '2026-12-09'),
        makeTask(id: 'd', dueDate: '2026-12-20'),
        makeTask(id: 'e'),
      ],
      selected: DateTime(2026, 12, 7),
    );
    expect(week.days.map((d) => d.taskCount), <int>[2, 0, 1, 0, 0, 0, 0]);
    expect(week.agenda.date, '2026-12-07');
    expect(week.agenda.taskCount, 2);
    expect(week.agenda.blocks.single.task.id, 'b');
  });

  test('hari terpilih di minggu lain memberi agenda hari itu', () {
    final WeekData week = WeekData.from(
      tasks: <Task>[makeTask(id: 'd', dueDate: '2026-12-20')],
      selected: DateTime(2026, 12, 20),
    );
    expect(week.days.first.dateText, '2026-12-14');
    expect(week.agenda.untimed.single.id, 'd');
  });

  test('jendela tidur menandai blok malam pada agenda hari terpilih', () {
    final WeekData week = WeekData.from(
      tasks: <Task>[
        makeTask(id: 'n', dueDate: '2026-12-07', startTime: '22:00'),
        makeTask(id: 'd', dueDate: '2026-12-07', startTime: '10:00'),
      ],
      selected: DateTime(2026, 12, 7),
      sleep: SleepWindow.from(bedtime: '21:00', targetMinutes: 480),
    );
    expect(week.agenda.pastBedtimeIds, <String>{'n'});
  });

  test('tanpa jendela tidur agenda tidak menandai apa pun', () {
    final WeekData week = WeekData.from(
      tasks: <Task>[
        makeTask(id: 'n', dueDate: '2026-12-07', startTime: '22:00'),
      ],
      selected: DateTime(2026, 12, 7),
    );
    expect(week.agenda.pastBedtimeIds, isEmpty);
  });
}
