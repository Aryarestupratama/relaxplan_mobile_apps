import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_planner.dart';
import 'package:relaxplan/core/notifications/sleep_reminder_planner.dart';
import 'package:relaxplan/core/texts/app_texts.dart';

String _at(DateTime d) => d.toIso8601String().substring(0, 16);

List<PlannedReminder> _build(
  List<ReminderTask> tasks, {
  String offsets = '1440,60,0',
  DateTime? now,
  int max = 200,
  bool hideTitle = false,
}) {
  return ReminderPlanner.build(
    tasks: tasks,
    reminderOffsets: offsets,
    now: now ?? DateTime(2026, 12, 9, 10),
    hideTitle: hideTitle,
    maxReminders: max,
  );
}

void main() {
  test('sembunyikan judul: judul netral, tanpa judul tugas di mana pun', () {
    const List<ReminderTask> tasks = <ReminderTask>[
      ReminderTask(
        id: 't1',
        title: 'Rahasia skripsi',
        dueDate: '2026-12-11',
        dueTime: '16:00',
      ),
      ReminderTask(id: 't2', title: 'Rahasia tanggal', dueDate: '2026-12-12'),
    ];
    final List<PlannedReminder> shown = _build(tasks);
    final List<PlannedReminder> hidden = _build(tasks, hideTitle: true);
    expect(hidden, hasLength(shown.length));
    expect(hidden, isNotEmpty);
    for (final PlannedReminder r in hidden) {
      expect(r.title, AppTexts.reminderTitleHidden);
      expect(r.title, 'Ada tugas yang menunggu');
      for (final String text in <String>[r.title, r.body, r.payload]) {
        expect(text.contains('Rahasia'), isFalse);
      }
    }
    // Hanya judul yang berubah: waktu, kunci, isi, dan payload sama.
    for (int i = 0; i < shown.length; i++) {
      expect(hidden[i].key, shown[i].key);
      expect(hidden[i].fireAt, shown[i].fireAt);
      expect(hidden[i].body, shown[i].body);
      expect(hidden[i].payload, shown[i].payload);
      expect(shown[i].title.contains('Rahasia'), isTrue);
    }
  });

  test('tugas berjam: tiga pengingat bawaan dengan teks dan payload ID', () {
    final List<PlannedReminder> r = _build(const <ReminderTask>[
      ReminderTask(
        id: 't1',
        title: 'Laporan',
        dueDate: '2026-12-11',
        dueTime: '16:00',
      ),
    ]);
    expect(r.map((e) => _at(e.fireAt)).toList(), <String>[
      '2026-12-10T16:00',
      '2026-12-11T15:00',
      '2026-12-11T16:00',
    ]);
    expect(r.map((e) => e.key).toList(), <String>[
      'task:t1:offset:1440',
      'task:t1:offset:60',
      'task:t1:offset:0',
    ]);
    expect(r[0].body, 'Tenggat besok pukul 16.00.');
    expect(r[1].body, 'Tenggat hari ini pukul 16.00.');
    expect(r.every((e) => e.payload == 'task:t1'), isTrue);
    expect(r[0].title, 'Laporan');
  });

  test('pengingat yang sudah lewat atau tepat sekarang tidak dibuat', () {
    final List<PlannedReminder> r = _build(const <ReminderTask>[
      ReminderTask(
        id: 't',
        title: 'X',
        dueDate: '2026-12-09',
        dueTime: '10:30',
      ),
    ]);
    expect(r, hasLength(1));
    expect(_at(r.single.fireAt), '2026-12-09T10:30');
    expect(
      _build(const <ReminderTask>[
        ReminderTask(
          id: 't',
          title: 'X',
          dueDate: '2026-12-09',
          dueTime: '10:00',
        ),
      ], offsets: '0'),
      isEmpty,
    );
  });

  test('tugas hanya bertanggal: pukul 09.00 dan selisih sehari digabung', () {
    final List<PlannedReminder> r = _build(const <ReminderTask>[
      ReminderTask(id: 't4', title: 'Tugas', dueDate: '2026-12-12'),
    ]);
    expect(r.map((e) => _at(e.fireAt)).toList(), <String>[
      '2026-12-11T09:00',
      '2026-12-12T09:00',
    ]);
    expect(r.map((e) => e.key).toList(), <String>[
      'task:t4:day:1',
      'task:t4:day:0',
    ]);
    expect(r[0].body, 'Tenggat besok.');
    expect(r[1].body, 'Tenggat hari ini.');
  });

  test(
    'tugas hanya bertanggal hari ini setelah pukul 09.00: tanpa pengingat',
    () {
      expect(
        _build(const <ReminderTask>[
          ReminderTask(id: 't', title: 'T', dueDate: '2026-12-09'),
        ], now: DateTime(2026, 12, 9, 9, 30)),
        isEmpty,
      );
    },
  );

  test('selisih beberapa hari dan lewat tengah malam', () {
    final List<PlannedReminder> days = _build(const <ReminderTask>[
      ReminderTask(
        id: 't6',
        title: 'T',
        dueDate: '2026-12-15',
        dueTime: '08:00',
      ),
    ], offsets: '4320');
    expect(days.single.body, 'Tenggat 3 hari lagi pukul 08.00.');
    expect(_at(days.single.fireAt), '2026-12-12T08:00');

    final List<PlannedReminder> night = _build(const <ReminderTask>[
      ReminderTask(
        id: 't7',
        title: 'T',
        dueDate: '2026-12-11',
        dueTime: '00:30',
      ),
    ], offsets: '90');
    expect(_at(night.single.fireAt), '2026-12-10T23:00');
    expect(night.single.body, 'Tenggat besok pukul 00.30.');
  });

  test('jendela 30 hari: batas masuk, lewat semenit keluar', () {
    final List<PlannedReminder> r = _build(const <ReminderTask>[
      ReminderTask(
        id: 'a',
        title: 'A',
        dueDate: '2027-01-08',
        dueTime: '10:00',
      ),
      ReminderTask(
        id: 'b',
        title: 'B',
        dueDate: '2027-01-08',
        dueTime: '10:01',
      ),
    ], offsets: '0');
    expect(r.map((e) => e.taskId).toList(), <String>['a']);
  });

  test(
    'batas maksimum memotong yang paling akhir; urutan masukan tak berpengaruh',
    () {
      final List<ReminderTask> tasks = <ReminderTask>[
        for (int i = 0; i < 120; i++)
          ReminderTask(
            id: 'm$i',
            title: 'T$i',
            dueDate: '2026-12-${(10 + i % 15).toString().padLeft(2, '0')}',
            dueTime: '${(8 + i % 10).toString().padLeft(2, '0')}:00',
          ),
      ];
      final List<PlannedReminder> all = _build(tasks, max: 1000);
      final List<PlannedReminder> capped = _build(tasks);
      expect(capped, hasLength(200));
      expect(
        capped.map((e) => e.key).toList(),
        all.take(200).map((e) => e.key).toList(),
      );
      final List<PlannedReminder> reversed = _build(tasks.reversed.toList());
      expect(
        reversed.map((e) => e.key).toList(),
        capped.map((e) => e.key).toList(),
      );
      expect(_build(tasks, max: 0), isEmpty);
    },
  );

  test(
    'tanggal tidak valid dilewati; selisih kosong berarti tanpa pengingat',
    () {
      expect(
        _build(const <ReminderTask>[
          ReminderTask(id: 'z', title: 'Z', dueDate: '2026-02-31'),
        ]),
        isEmpty,
      );
      expect(
        _build(const <ReminderTask>[
          ReminderTask(
            id: 'y',
            title: 'Y',
            dueDate: '2026-12-20',
            dueTime: '10:00',
          ),
        ], offsets: ''),
        isEmpty,
      );
    },
  );

  group('pengingat tidur ikut jadwal (TASK-P077)', () {
    const SleepPlan sleepOn = SleepPlan(
      bedtime: '21:00',
      targetMinutes: 480,
      bedtimeEnabled: true,
      affirmationEnabled: true,
    );
    const SleepPlan sleepOff = SleepPlan(
      bedtime: '21:00',
      targetMinutes: 480,
      bedtimeEnabled: false,
      affirmationEnabled: false,
    );
    final DateTime now = DateTime(2026, 12, 9, 10);

    List<ReminderTask> manyTasks(int count) => <ReminderTask>[
      for (int i = 0; i < count; i++)
        ReminderTask(
          id: 'k$i',
          title: 'Tugas $i',
          dueDate: '2026-12-${(10 + i % 10).toString().padLeft(2, '0')}',
          dueTime: '1${i % 10}:00',
        ),
    ];

    test('tanpa pengaturan tidur atau semuanya mati: sama seperti Fase 1', () {
      final List<ReminderTask> tasks = manyTasks(3);
      final List<String> base = _build(tasks).map((r) => r.key).toList();

      final List<String> off = ReminderPlanner.build(
        tasks: tasks,
        reminderOffsets: '1440,60,0',
        now: now,
        sleep: sleepOff,
      ).map((r) => r.key).toList();

      expect(off, base);
    });

    test('pengingat tidur dan tugas digabung, urut menurut waktu', () {
      final List<PlannedReminder> list = ReminderPlanner.build(
        tasks: const <ReminderTask>[
          ReminderTask(
            id: 't1',
            title: 'Laporan',
            dueDate: '2026-12-10',
            dueTime: '08:00',
          ),
        ],
        reminderOffsets: '0',
        now: now,
        sleep: sleepOn,
      );

      final List<String> keys = list.map((r) => r.key).toList();
      expect(keys.take(3).toList(), <String>[
        'sleep:bedtime:2026-12-09',
        'sleep:mid:2026-12-09',
        'task:t1:offset:0',
      ]);
      for (int i = 1; i < list.length; i++) {
        expect(list[i].fireAt.isBefore(list[i - 1].fireAt), isFalse);
      }
    });

    test('jatah tidur dihitung lebih dulu; tugas mengisi sisa batas', () {
      // 28 pengingat tidur tersedia; batas 40 menyisakan 12 untuk tugas
      // walau tugasnya jauh lebih banyak.
      final List<PlannedReminder> list = ReminderPlanner.build(
        tasks: manyTasks(20),
        reminderOffsets: '1440,60,0',
        now: now,
        sleep: sleepOn,
        maxReminders: 40,
      );

      expect(list, hasLength(40));
      expect(list.where((r) => r.key.startsWith('sleep:')), hasLength(28));
      expect(list.where((r) => r.key.startsWith('task:')), hasLength(12));
    });

    test('batas total tidak pernah dilewati dan tidur dipotong bila perlu', () {
      final List<PlannedReminder> list = ReminderPlanner.build(
        tasks: manyTasks(20),
        reminderOffsets: '1440,60,0',
        now: now,
        sleep: sleepOn,
        maxReminders: 10,
      );

      expect(list, hasLength(10));
      expect(list.every((r) => r.channel != ReminderChannel.deadline), isTrue);
    });

    test('tanpa selisih tugas, pengingat tidur tetap dibuat', () {
      final List<PlannedReminder> list = ReminderPlanner.build(
        tasks: manyTasks(3),
        reminderOffsets: '',
        now: now,
        sleep: sleepOn,
      );

      expect(list, hasLength(28));
      expect(list.every((r) => r.key.startsWith('sleep:')), isTrue);
    });
  });

  test('pengingat per tugas menggantikan pengaturan global', () {
    final List<PlannedReminder> r = _build(const <ReminderTask>[
      ReminderTask(
        id: 'own',
        title: 'Sendiri',
        dueDate: '2026-12-11',
        dueTime: '16:00',
        reminderOffsets: '30',
      ),
      ReminderTask(
        id: 'glob',
        title: 'Global',
        dueDate: '2026-12-11',
        dueTime: '16:00',
      ),
    ]);
    final List<PlannedReminder> own = r
        .where((PlannedReminder x) => x.taskId == 'own')
        .toList();
    expect(own, hasLength(1));
    expect(own.single.key, 'task:own:offset:30');
    expect(_at(own.single.fireAt), '2026-12-11T15:30');
    // Tugas tanpa pilihan sendiri tetap mengikuti pengaturan global.
    expect(r.where((PlannedReminder x) => x.taskId == 'glob'), hasLength(3));
  });

  test('pengaturan global kosong tidak mematikan pengingat milik tugas', () {
    final List<PlannedReminder> r = _build(const <ReminderTask>[
      ReminderTask(
        id: 'own',
        title: 'Sendiri',
        dueDate: '2026-12-11',
        dueTime: '16:00',
        reminderOffsets: '0',
      ),
      ReminderTask(
        id: 'glob',
        title: 'Global',
        dueDate: '2026-12-11',
        dueTime: '16:00',
      ),
    ], offsets: '');
    expect(r, hasLength(1));
    expect(r.single.key, 'task:own:offset:0');
    expect(_at(r.single.fireAt), '2026-12-11T16:00');
  });
}
