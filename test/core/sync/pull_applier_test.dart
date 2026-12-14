import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/core/sync/pull_applier.dart';

JsonMap _task(String id, String updatedAt, {String title = 'Dari server'}) {
  return <String, Object?>{
    'entity': 'task',
    'id': id,
    'deleted': false,
    'updated_at': updatedAt,
    'data': <String, Object?>{
      'category_id': null,
      'title': title,
      'priority': 1,
      'status': 0,
      'due_date': '2026-12-09',
      'due_time': '16:00',
    },
  };
}

void main() {
  late AppDatabase db;
  late PullApplier applier;
  const Set<String> none = <String>{};

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    applier = PullApplier(db);
  });
  tearDown(() => db.close());

  Future<Task?> taskById(String id) =>
      (db.select(db.tasks)..where((t) => t.id.equals(id))).getSingleOrNull();

  test('menyisipkan baris baru dengan createdAt dari updated_at', () async {
    final PullApplyResult r = await applier.apply(
      <JsonMap>[_task('t1', '2026-12-06T09:00:00.000000Z')],
      pendingKeys: none,
      forceKeys: none,
    );
    expect(r.applied, 1);
    final Task? task = await taskById('t1');
    expect(task?.title, 'Dari server');
    expect(task?.dueTime, '16:00');
    expect(task?.createdAt, '2026-12-06T09:00:00.000000Z');
  });

  test('idempoten dan menimpa bila server tidak lebih lama', () async {
    await applier.apply(
      <JsonMap>[_task('t1', '2026-12-06T09:00:00.000000Z')],
      pendingKeys: none,
      forceKeys: none,
    );
    await applier.apply(
      <JsonMap>[_task('t1', '2026-12-06T09:00:00.000000Z', title: 'Ubah')],
      pendingKeys: none,
      forceKeys: none,
    );
    expect((await taskById('t1'))?.title, 'Ubah');
    expect(await db.select(db.tasks).get(), hasLength(1));
  });

  test('perubahan yang lebih lama dilewati', () async {
    await applier.apply(
      <JsonMap>[_task('t1', '2026-12-06T09:00:05.000000Z')],
      pendingKeys: none,
      forceKeys: none,
    );
    final PullApplyResult r = await applier.apply(
      <JsonMap>[_task('t1', '2026-12-06T09:00:01.000000Z', title: 'Lama')],
      pendingKeys: none,
      forceKeys: none,
    );
    expect(r.skipped, 1);
    expect((await taskById('t1'))?.title, 'Dari server');
  });

  test('baris dengan mutasi menunggu tidak ditimpa', () async {
    await applier.apply(
      <JsonMap>[_task('t1', '2026-12-06T09:00:00.000000Z')],
      pendingKeys: none,
      forceKeys: none,
    );
    final PullApplyResult r = await applier.apply(
      <JsonMap>[_task('t1', '2026-12-06T10:00:00.000000Z', title: 'Server')],
      pendingKeys: <String>{Outbox.keyOf('task', 't1')},
      forceKeys: none,
    );
    expect(r.skipped, 1);
    expect((await taskById('t1'))?.title, 'Dari server');
  });

  test('forceKeys memulihkan walau cap waktu lokal lebih baru', () async {
    await applier.apply(
      <JsonMap>[_task('t1', '2026-12-06T12:00:00.000000Z', title: 'Lokal')],
      pendingKeys: none,
      forceKeys: none,
    );
    await applier.apply(
      <JsonMap>[_task('t1', '2026-12-06T09:00:00.000000Z', title: 'Server')],
      pendingKeys: none,
      forceKeys: <String>{Outbox.keyOf('task', 't1')},
    );
    expect((await taskById('t1'))?.title, 'Server');
  });

  test('tombstone menghapus tugas beserta subtugasnya', () async {
    await applier.apply(
      <JsonMap>[
        _task('t1', '2026-12-06T09:00:00.000000Z'),
        <String, Object?>{
          'entity': 'subtask',
          'id': 's1',
          'deleted': false,
          'updated_at': '2026-12-06T09:00:00.000000Z',
          'data': <String, Object?>{
            'task_id': 't1',
            'title': 'Langkah',
            'done': true,
            'sort_order': 0,
          },
        },
      ],
      pendingKeys: none,
      forceKeys: none,
    );
    expect(await db.select(db.subtasks).get(), hasLength(1));
    await applier.apply(
      <JsonMap>[
        <String, Object?>{
          'entity': 'task',
          'id': 't1',
          'deleted': true,
          'updated_at': '2026-12-06T10:00:00.000000Z',
          'data': null,
        },
      ],
      pendingKeys: none,
      forceKeys: none,
    );
    expect(await taskById('t1'), isNull);
    expect(await db.select(db.subtasks).get(), isEmpty);
  });

  test('settings `me` memperbarui baris lokal', () async {
    await applier.apply(
      <JsonMap>[
        <String, Object?>{
          'entity': 'settings',
          'id': 'me',
          'deleted': false,
          'updated_at': '2026-12-06T09:00:00.000000Z',
          'data': <String, Object?>{'bedtime': '22:30', 'day_start_hour': 5},
        },
      ],
      pendingKeys: none,
      forceKeys: none,
    );
    final SettingsRow row = await db.select(db.userSettings).getSingle();
    expect(row.id, 'me');
    expect(row.bedtime, '22:30');
    expect(row.dayStartHour, 5);
    expect(row.sleepTargetMinutes, 480);
  });

  test('tugas membawa start_time dan end_time dari server', () async {
    JsonMap withBlock(String updatedAt, String? start, String? end) {
      final JsonMap change = _task('t1', updatedAt);
      final Map<String, Object?> data = change['data']! as Map<String, Object?>;
      data['start_time'] = start;
      data['end_time'] = end;
      return change;
    }

    await applier.apply(
      <JsonMap>[withBlock('2026-12-06T09:00:00.000000Z', '09:00', '10:30')],
      pendingKeys: none,
      forceKeys: none,
    );
    Task? task = await taskById('t1');
    expect(task?.startTime, '09:00');
    expect(task?.endTime, '10:30');

    // Blok dihapus di perangkat lain: kolom kembali kosong.
    await applier.apply(
      <JsonMap>[withBlock('2026-12-06T10:00:00.000000Z', null, null)],
      pendingKeys: none,
      forceKeys: none,
    );
    task = await taskById('t1');
    expect(task?.startTime, isNull);
    expect(task?.endTime, isNull);
  });

  test('tugas lama tanpa kunci jam blok tetap terbaca', () async {
    await applier.apply(
      <JsonMap>[_task('t1', '2026-12-06T09:00:00.000000Z')],
      pendingKeys: none,
      forceKeys: none,
    );
    final Task? task = await taskById('t1');
    expect(task?.startTime, isNull);
    expect(task?.endTime, isNull);
  });

  test(
    'settings menerapkan kolom Pomodoro; bila tak ada, bawaan tetap',
    () async {
      await applier.apply(
        <JsonMap>[
          <String, Object?>{
            'entity': 'settings',
            'id': 'me',
            'deleted': false,
            'updated_at': '2026-12-06T09:00:00.000000Z',
            'data': <String, Object?>{'bedtime': '22:30'},
          },
        ],
        pendingKeys: none,
        forceKeys: none,
      );
      SettingsRow row = await db.select(db.userSettings).getSingle();
      expect(row.pomodoroFocusMinutes, 25);
      expect(row.pomodoroShortBreakMinutes, 5);
      expect(row.pomodoroLongBreakMinutes, 15);
      expect(row.pomodoroCycles, 4);

      await applier.apply(
        <JsonMap>[
          <String, Object?>{
            'entity': 'settings',
            'id': 'me',
            'deleted': false,
            'updated_at': '2026-12-06T10:00:00.000000Z',
            'data': <String, Object?>{
              'pomodoro_focus_minutes': 50,
              'pomodoro_short_break_minutes': 10,
              'pomodoro_long_break_minutes': 30,
              'pomodoro_cycles': 3,
            },
          },
        ],
        pendingKeys: none,
        forceKeys: none,
      );
      row = await db.select(db.userSettings).getSingle();
      expect(row.pomodoroFocusMinutes, 50);
      expect(row.pomodoroShortBreakMinutes, 10);
      expect(row.pomodoroLongBreakMinutes, 30);
      expect(row.pomodoroCycles, 3);
      expect(row.bedtime, '22:30');
    },
  );

  JsonMap session(
    String id,
    String updatedAt, {
    String? taskId,
    bool completed = true,
  }) {
    return <String, Object?>{
      'entity': 'focus_session',
      'id': id,
      'deleted': false,
      'updated_at': updatedAt,
      'data': <String, Object?>{
        'task_id': taskId,
        'kind': 'focus',
        'planned_seconds': 1500,
        'actual_seconds': 1500,
        'started_at': '2026-12-06T08:00:00.000000Z',
        'ended_at': '2026-12-06T08:25:00.000000Z',
        'completed': completed,
      },
    };
  }

  test(
    'focus_session disisipkan, diperbarui, dan dihapus oleh tombstone',
    () async {
      final PullApplyResult added = await applier.apply(
        <JsonMap>[session('f1', '2026-12-06T09:00:00.000000Z', taskId: 't1')],
        pendingKeys: none,
        forceKeys: none,
      );
      expect(added.applied, 1);
      FocusSession row = await db.select(db.focusSessions).getSingle();
      expect(row.kind, 'focus');
      expect(row.plannedSeconds, 1500);
      expect(row.actualSeconds, 1500);
      expect(row.startedAt, '2026-12-06T08:00:00.000000Z');
      expect(row.endedAt, '2026-12-06T08:25:00.000000Z');
      expect(row.taskId, 't1');
      expect(row.completed, isTrue);
      expect(row.createdAt, '2026-12-06T09:00:00.000000Z');

      // Server mengosongkan task_id (tugas kedaluwarsa dibuang).
      await applier.apply(
        <JsonMap>[
          session('f1', '2026-12-06T10:00:00.000000Z', completed: false),
        ],
        pendingKeys: none,
        forceKeys: none,
      );
      row = await db.select(db.focusSessions).getSingle();
      expect(row.taskId, isNull);
      expect(row.completed, isFalse);

      await applier.apply(
        <JsonMap>[
          <String, Object?>{
            'entity': 'focus_session',
            'id': 'f1',
            'deleted': true,
            'updated_at': '2026-12-06T11:00:00.000000Z',
            'data': null,
          },
        ],
        pendingKeys: none,
        forceKeys: none,
      );
      expect(await db.select(db.focusSessions).get(), isEmpty);
    },
  );

  test('focus_session tanpa kind dihitung invalid', () async {
    final JsonMap broken = session('f1', '2026-12-06T09:00:00.000000Z');
    (broken['data']! as Map<String, Object?>).remove('kind');
    final PullApplyResult r = await applier.apply(
      <JsonMap>[broken],
      pendingKeys: none,
      forceKeys: none,
    );
    expect(r.invalid, 1);
    expect(await db.select(db.focusSessions).get(), isEmpty);
  });

  test('tombstone tugas tidak menghapus sesi fokusnya', () async {
    await applier.apply(
      <JsonMap>[
        _task('t1', '2026-12-06T09:00:00.000000Z'),
        session('f1', '2026-12-06T09:00:00.000000Z', taskId: 't1'),
      ],
      pendingKeys: none,
      forceKeys: none,
    );
    await applier.apply(
      <JsonMap>[
        <String, Object?>{
          'entity': 'task',
          'id': 't1',
          'deleted': true,
          'updated_at': '2026-12-06T10:00:00.000000Z',
          'data': null,
        },
      ],
      pendingKeys: none,
      forceKeys: none,
    );
    expect(await taskById('t1'), isNull);
    expect(await db.select(db.focusSessions).get(), hasLength(1));
  });

  test('data rusak dihitung invalid, entitas asing dilewati', () async {
    final PullApplyResult r = await applier.apply(
      <JsonMap>[
        <String, Object?>{
          'entity': 'task',
          'id': 'x',
          'deleted': false,
          'updated_at': '2026-12-06T09:00:00.000000Z',
          'data': <String, Object?>{'priority': 1},
        },
        <String, Object?>{
          'entity': 'attachment',
          'id': 'f',
          'deleted': false,
          'updated_at': '2026-12-06T09:00:00.000000Z',
          'data': <String, Object?>{},
        },
      ],
      pendingKeys: none,
      forceKeys: none,
    );
    expect(r.invalid, 1);
    expect(r.skipped, 1);
    expect(await db.select(db.tasks).get(), isEmpty);
  });
}
