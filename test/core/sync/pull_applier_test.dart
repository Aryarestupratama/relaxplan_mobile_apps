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
          'entity': 'focus_session',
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
