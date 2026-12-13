import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/sleep_window.dart';
import 'package:relaxplan/features/schedule/state/day_agenda.dart';

import '../tasks/task_fixtures.dart';

void main() {
  const String day = '2026-12-07';

  group('bentrok (FR-P022)', conflictTests);
  group('melewati jam tidur (FR-P022)', pastBedtimeTests);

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

void conflictTests() {
  const String day = '2026-12-07';

  test('blok yang beririsan masuk conflictIds; yang terpisah tidak', () {
    final DayAgenda agenda = DayAgenda.from(<Task>[
      makeTask(id: 'a', dueDate: day, startTime: '09:00', endTime: '10:00'),
      makeTask(id: 'b', dueDate: day, startTime: '09:30', endTime: '10:30'),
      makeTask(id: 'c', dueDate: day, startTime: '13:00', endTime: '14:00'),
    ], day);
    expect(agenda.conflictIds, <String>{'a', 'b'});
    expect(agenda.hasConflict, isTrue);
    expect(agenda.isConflict(agenda.blocks[0].task), isTrue);
    expect(agenda.isConflict(agenda.blocks[2].task), isFalse);
  });

  test('blok tanpa jam selesai dianggap satu jam', () {
    final DayAgenda overlap = DayAgenda.from(<Task>[
      makeTask(id: 'a', dueDate: day, startTime: '09:00'),
      makeTask(id: 'b', dueDate: day, startTime: '09:30', endTime: '10:00'),
    ], day);
    expect(overlap.conflictIds, <String>{'a', 'b'});

    final DayAgenda apart = DayAgenda.from(<Task>[
      makeTask(id: 'a', dueDate: day, startTime: '09:00'),
      makeTask(id: 'b', dueDate: day, startTime: '10:00', endTime: '11:00'),
    ], day);
    expect(apart.conflictIds, isEmpty);
  });

  test('endMinutes memakai jam selesai atau satu jam setelah mulai', () {
    final DayAgenda agenda = DayAgenda.from(<Task>[
      makeTask(id: 'a', dueDate: day, startTime: '09:00', endTime: '09:45'),
      makeTask(id: 'b', dueDate: day, startTime: '10:00'),
      // Jam selesai tidak sah (sebelum mulai) dibuang, jadi satu jam.
      makeTask(id: 'c', dueDate: day, startTime: '11:00', endTime: '10:00'),
    ], day);
    expect(agenda.blocks[0].endMinutes, 9 * 60 + 45);
    expect(agenda.blocks[1].endMinutes, 11 * 60);
    expect(agenda.blocks[2].endMinutes, 12 * 60);
  });

  test('tugas selesai dan tugas tanpa jam tidak dihitung bentrok', () {
    final DayAgenda agenda = DayAgenda.from(<Task>[
      makeTask(
        id: 'done',
        dueDate: day,
        startTime: '09:00',
        endTime: '10:00',
        status: 2,
      ),
      makeTask(id: 'a', dueDate: day, startTime: '09:30', endTime: '10:30'),
      makeTask(id: 'free', dueDate: day),
    ], day);
    expect(agenda.conflictIds, isEmpty);
    expect(agenda.hasConflict, isFalse);
  });

  test('blok pada tanggal lain tidak ikut membandingkan', () {
    final DayAgenda agenda = DayAgenda.from(<Task>[
      makeTask(id: 'a', dueDate: day, startTime: '09:00', endTime: '10:00'),
      makeTask(
        id: 'b',
        dueDate: '2026-12-08',
        startTime: '09:00',
        endTime: '10:00',
      ),
    ], day);
    expect(agenda.conflictIds, isEmpty);
  });
}

void pastBedtimeTests() {
  const String day = '2026-12-07';
  final SleepWindow sleep = SleepWindow.from(
    bedtime: '21:00',
    targetMinutes: 480,
  )!;

  test('blok malam dan dini hari ditandai; blok siang tidak', () {
    final DayAgenda agenda = DayAgenda.from(
      <Task>[
        makeTask(
          id: 'noon',
          dueDate: day,
          startTime: '12:00',
          endTime: '13:00',
        ),
        makeTask(
          id: 'night',
          dueDate: day,
          startTime: '22:00',
          endTime: '23:00',
        ),
        makeTask(
          id: 'dawn',
          dueDate: day,
          startTime: '03:00',
          endTime: '04:00',
        ),
      ],
      day,
      sleep: sleep,
    );
    expect(agenda.pastBedtimeIds, <String>{'night', 'dawn'});
    final Task noon = agenda.blocks.firstWhere((b) => b.task.id == 'noon').task;
    expect(agenda.isPastBedtime(noon), isFalse);
    final Task night = agenda.blocks
        .firstWhere((b) => b.task.id == 'night')
        .task;
    expect(agenda.isPastBedtime(night), isTrue);
  });

  test('tanpa jendela tidur tidak ada yang ditandai', () {
    final DayAgenda agenda = DayAgenda.from(<Task>[
      makeTask(id: 'night', dueDate: day, startTime: '22:00', endTime: '23:00'),
    ], day);
    expect(agenda.pastBedtimeIds, isEmpty);
  });

  test('tugas selesai dan tugas tanpa jam tidak ditandai', () {
    final DayAgenda agenda = DayAgenda.from(
      <Task>[
        makeTask(
          id: 'done',
          dueDate: day,
          startTime: '22:00',
          endTime: '23:00',
          status: 2,
        ),
        makeTask(id: 'free', dueDate: day),
      ],
      day,
      sleep: sleep,
    );
    expect(agenda.pastBedtimeIds, isEmpty);
  });

  test('blok tanpa jam selesai dihitung satu jam', () {
    final DayAgenda agenda = DayAgenda.from(
      <Task>[
        makeTask(id: 'a', dueDate: day, startTime: '20:30'),
        makeTask(id: 'b', dueDate: day, startTime: '19:30'),
      ],
      day,
      sleep: sleep,
    );
    expect(agenda.pastBedtimeIds, <String>{'a'});
  });

  test('melewati jam tidur tidak sama dengan bentrok antarblok', () {
    final DayAgenda agenda = DayAgenda.from(
      <Task>[
        makeTask(
          id: 'night',
          dueDate: day,
          startTime: '22:00',
          endTime: '23:00',
        ),
      ],
      day,
      sleep: sleep,
    );
    expect(agenda.conflictIds, isEmpty);
    expect(agenda.hasConflict, isFalse);
  });
}
