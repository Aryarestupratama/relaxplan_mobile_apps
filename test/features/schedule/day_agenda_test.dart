import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/schedule/state/day_agenda.dart';

import '../tasks/task_fixtures.dart';

void main() {
  const String day = '2026-12-07';

  test('hanya tugas pada tanggal itu yang masuk', () {
    final DayAgenda agenda = DayAgenda.from(<Task>[
      makeTask(id: 'a', dueDate: day),
      makeTask(id: 'b', dueDate: '2026-12-08'),
      makeTask(id: 'c'),
    ], day);
    expect(agenda.taskCount, 1);
    expect(agenda.untimed.single.id, 'a');
    expect(agenda.blocks, isEmpty);
  });

  test('blok memuat jam mulai dan selesai, diurutkan menurut jam mulai', () {
    final DayAgenda agenda = DayAgenda.from(<Task>[
      makeTask(id: 'late', dueDate: day, startTime: '14:00', endTime: '15:00'),
      makeTask(id: 'early', dueDate: day, startTime: '08:30', endTime: '09:00'),
    ], day);
    expect(agenda.blocks.map((b) => b.task.id), <String>['early', 'late']);
    expect(agenda.blocks.first.start, '08:30');
    expect(agenda.blocks.first.end, '09:00');
    expect(agenda.blocks.first.startMinutes, 8 * 60 + 30);
    expect(agenda.untimed, isEmpty);
  });

  test(
    'jam mulai sama: yang punya jam selesai lebih awal dulu, lalu judul',
    () {
      final DayAgenda agenda = DayAgenda.from(<Task>[
        makeTask(id: 'open', title: 'A', dueDate: day, startTime: '09:00'),
        makeTask(
          id: 'long',
          title: 'B',
          dueDate: day,
          startTime: '09:00',
          endTime: '11:00',
        ),
        makeTask(
          id: 'short',
          title: 'C',
          dueDate: day,
          startTime: '09:00',
          endTime: '10:00',
        ),
      ], day);
      expect(agenda.blocks.map((b) => b.task.id), <String>[
        'short',
        'long',
        'open',
      ]);
    },
  );

  test('jam selesai tidak sah (tidak setelah jam mulai) dibuang', () {
    final DayAgenda agenda = DayAgenda.from(<Task>[
      makeTask(id: 'a', dueDate: day, startTime: '10:00', endTime: '10:00'),
      makeTask(id: 'b', dueDate: day, startTime: '10:00', endTime: '09:00'),
      makeTask(id: 'c', dueDate: day, startTime: '10:00', endTime: 'xx'),
    ], day);
    expect(agenda.blocks, hasLength(3));
    for (final TimeBlock block in agenda.blocks) {
      expect(block.end, isNull);
    }
  });

  test('jam mulai rusak: tugas jatuh ke daftar tanpa jam', () {
    final DayAgenda agenda = DayAgenda.from(<Task>[
      makeTask(id: 'a', dueDate: day, startTime: '25:00'),
    ], day);
    expect(agenda.blocks, isEmpty);
    expect(agenda.untimed.single.id, 'a');
  });

  test('tanpa jam: belum selesai dulu, selesai di bawahnya', () {
    final DayAgenda agenda = DayAgenda.from(<Task>[
      makeTask(
        id: 'done',
        dueDate: day,
        status: 2,
        completedAt: '2026-12-07T02:00:00.000Z',
      ),
      makeTask(id: 'todo', dueDate: day),
    ], day);
    expect(agenda.untimed.map((t) => t.id), <String>['todo', 'done']);
  });

  test('tugas dengan dueTime tetapi tanpa blok masuk daftar tanpa jam', () {
    final DayAgenda agenda = DayAgenda.from(<Task>[
      makeTask(id: 'a', dueDate: day, dueTime: '16:00'),
    ], day);
    expect(agenda.blocks, isEmpty);
    expect(agenda.untimed.single.id, 'a');
  });

  test('hari tanpa tugas kosong', () {
    final DayAgenda agenda = DayAgenda.from(<Task>[], day);
    expect(agenda.isEmpty, isTrue);
    expect(agenda.taskCount, 0);
  });
}
