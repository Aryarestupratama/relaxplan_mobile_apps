import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/tasks/data/subtask_repository.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_repository.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Outbox yang selalu gagal, untuk menguji atomisitas transaksi.
class _FailingOutbox extends Outbox {
  _FailingOutbox(super.db, {required super.newId, required super.clock});

  @override
  Future<void> enqueue({
    required SyncEntity entity,
    required SyncOp op,
    required String entityId,
    Map<String, Object?>? data,
  }) {
    throw StateError('antrean gagal');
  }
}

class _Env {
  _Env() : db = AppDatabase(NativeDatabase.memory()) {
    outbox = Outbox(db, newId: _id, clock: _clock);
    tasks = TaskRepository(db, outbox, newId: _id, clock: _clock);
    subtasks = SubtaskRepository(db, outbox, newId: _id, clock: _clock);
  }

  final AppDatabase db;
  late final Outbox outbox;
  late final TaskRepository tasks;
  late final SubtaskRepository subtasks;

  int _counter = 0;
  DateTime now = DateTime.utc(2026, 12, 6, 9, 30);

  String _id() => 'id-${++_counter}';
  DateTime _clock() => now;

  Future<List<Task>> allTasks() => db.select(db.tasks).get();
}

void main() {
  late _Env env;

  setUp(() => env = _Env());
  tearDown(() => env.db.close());

  group('basis data', () {
    test('baris pengaturan tunggal dibuat dengan nilai bawaan', () async {
      final List<SettingsRow> rows = await env.db
          .select(env.db.userSettings)
          .get();
      expect(rows, hasLength(1));
      expect(rows.single.bedtime, '21:00');
      expect(rows.single.reminderOffsets, '1440,60,0');
      expect(rows.single.dayStartHour, 4);
    });
  });

  group('create', () {
    test('menulis baris lokal dan satu mutasi upsert', () async {
      final String id = await env.tasks.create(
        const TaskDraft(
          title: '  Laporan praktikum  ',
          description: '  ',
          dueDate: '2026-12-09',
          dueTime: '16:00',
          estimateMinutes: 120,
          priority: TaskPriority.high,
        ),
      );

      final Task task = (await env.allTasks()).single;
      expect(task.id, id);
      expect(task.title, 'Laporan praktikum');
      expect(task.description, isNull);
      expect(task.status, TaskStatus.todo);
      expect(task.source, TaskSource.manual);
      expect(task.createdAt, '2026-12-06T09:30:00.000Z');

      final List<OutboxEntry> queue = await env.outbox.pending();
      expect(queue, hasLength(1));
      expect(queue.single.entity, 'task');
      expect(queue.single.op, 'upsert');
      expect(queue.single.entityId, id);
      final Map<String, Object?> payload =
          jsonDecode(queue.single.payloadJson) as Map<String, Object?>;
      expect(payload['title'], 'Laporan praktikum');
      expect(payload['due_date'], '2026-12-09');
      expect(payload['due_time'], '16:00');
      expect(payload['priority'], 1);
      expect(payload['estimate_minutes'], 120);
    });

    test('pengingat per tugas tersimpan dan ikut ke mutasi', () async {
      await env.tasks.create(
        const TaskDraft(
          title: 'Laporan',
          dueDate: '2026-12-09',
          reminderOffsets: '30',
        ),
      );

      expect((await env.allTasks()).single.reminderOffsets, '30');
      final Map<String, Object?> payload =
          jsonDecode((await env.outbox.pending()).single.payloadJson)
              as Map<String, Object?>;
      expect(payload['reminder_offsets'], '30');
    });

    test('tanpa tenggat, pengingat tugas dikosongkan', () async {
      await env.tasks.create(
        const TaskDraft(title: 'Laporan', reminderOffsets: '30'),
      );

      expect((await env.allTasks()).single.reminderOffsets, isNull);
    });

    test('create dengan subtugas: induk lebih dulu, satu transaksi', () async {
      final String id = await env.tasks.create(
        const TaskDraft(
          title: 'Laporan',
          subtasks: <String>['  Kumpulkan referensi ', '   ', 'Susun kerangka'],
        ),
      );

      final List<Subtask> rows = await env.db.select(env.db.subtasks).get();
      expect(rows.map((Subtask s) => s.title), <String>[
        'Kumpulkan referensi',
        'Susun kerangka',
      ]);
      expect(rows.map((Subtask s) => s.taskId).toSet(), <String>{id});
      expect(rows.map((Subtask s) => s.sortOrder), <int>[0, 1]);

      final List<OutboxEntry> queue = await env.outbox.pending();
      expect(queue.map((OutboxEntry e) => e.entity), <String>[
        'task',
        'subtask',
        'subtask',
      ]);
      expect(queue.first.entityId, id);
    });

    test('gagal menulis antrean subtugas membatalkan tugas juga', () async {
      final TaskRepository failing = TaskRepository(
        env.db,
        _FailingOutbox(env.db, newId: () => 'x', clock: () => env.now),
        newId: () => 'task-x',
        clock: () => env.now,
      );
      await expectLater(
        failing.create(const TaskDraft(title: 'A', subtasks: <String>['Satu'])),
        throwsA(isA<StateError>()),
      );
      expect(await env.allTasks(), isEmpty);
      expect(await env.db.select(env.db.subtasks).get(), isEmpty);
    });

    test('update mengabaikan subtugas di draft', () async {
      final String id = await env.tasks.create(const TaskDraft(title: 'A'));
      await env.tasks.update(
        id,
        const TaskDraft(title: 'A', subtasks: <String>['Tidak dibuat']),
      );
      expect(await env.db.select(env.db.subtasks).get(), isEmpty);
    });

    test('jam tanpa tanggal dibuang', () async {
      await env.tasks.create(const TaskDraft(title: 'A', dueTime: '10:00'));
      expect((await env.allTasks()).single.dueTime, isNull);
    });

    test('gagal menulis antrean membatalkan tulis lokal (RULE-P034)', () async {
      final TaskRepository failing = TaskRepository(
        env.db,
        _FailingOutbox(env.db, newId: () => 'x', clock: () => env.now),
        newId: () => 'task-x',
        clock: () => env.now,
      );
      await expectLater(
        failing.create(const TaskDraft(title: 'A')),
        throwsA(isA<StateError>()),
      );
      expect(await env.allTasks(), isEmpty);
    });
  });

  group('update dan status', () {
    test('update mengganti isian dan menambah mutasi', () async {
      final String id = await env.tasks.create(const TaskDraft(title: 'A'));
      env.now = DateTime.utc(2026, 12, 7);
      await env.tasks.update(
        id,
        const TaskDraft(title: 'B', dueDate: '2026-12-10'),
      );

      final Task task = (await env.allTasks()).single;
      expect(task.title, 'B');
      expect(task.dueDate, '2026-12-10');
      expect(task.updatedAt, '2026-12-07T00:00:00.000Z');
      expect(await env.outbox.pending(), hasLength(2));
    });

    test(
      'update tugas yang tidak ada melempar TaskNotFoundException',
      () async {
        await expectLater(
          env.tasks.update('tidak-ada', const TaskDraft(title: 'B')),
          throwsA(isA<TaskNotFoundException>()),
        );
      },
    );

    test(
      'selesai mengisi completed_at, kembali ke Belum mengosongkan',
      () async {
        final String id = await env.tasks.create(const TaskDraft(title: 'A'));
        await env.tasks.setStatus(id, TaskStatus.done);
        expect(
          (await env.allTasks()).single.completedAt,
          '2026-12-06T09:30:00.000Z',
        );

        await env.tasks.setStatus(id, TaskStatus.todo);
        final Task task = (await env.allTasks()).single;
        expect(task.status, TaskStatus.todo);
        expect(task.completedAt, isNull);
      },
    );

    test('urutan antrean mengikuti urutan tulis', () async {
      final String a = await env.tasks.create(const TaskDraft(title: 'A'));
      final String b = await env.tasks.create(const TaskDraft(title: 'B'));
      await env.tasks.setStatus(a, TaskStatus.doing);
      final List<OutboxEntry> queue = await env.outbox.pending();
      expect(queue.map((OutboxEntry e) => e.entityId), <String>[a, b, a]);
      expect(queue.map((OutboxEntry e) => e.seq), <int>[1, 2, 3]);
    });
  });

  group('jam blok (Fase 2)', () {
    Future<void> setBlock(String id, String start, String end) {
      return (env.db.update(env.db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(startTime: Value(start), endTime: Value(end)),
      );
    }

    test('mutasi tugas selalu memuat start_time dan end_time', () async {
      await env.tasks.create(const TaskDraft(title: 'A'));
      final Map<String, Object?> payload = jsonDecode(
        (await env.outbox.pending()).single.payloadJson,
      ) as Map<String, Object?>;
      expect(payload.containsKey('start_time'), isTrue);
      expect(payload.containsKey('end_time'), isTrue);
      expect(payload['start_time'], isNull);
    });

    test('create menyimpan blok jam dan mengirimnya', () async {
      await env.tasks.create(
        const TaskDraft(
          title: 'A',
          dueDate: '2026-12-09',
          startTime: '09:00',
          endTime: '10:30',
        ),
      );
      final Task task = (await env.allTasks()).single;
      expect(task.startTime, '09:00');
      expect(task.endTime, '10:30');
      final Map<String, Object?> payload = jsonDecode(
        (await env.outbox.pending()).single.payloadJson,
      ) as Map<String, Object?>;
      expect(payload['start_time'], '09:00');
      expect(payload['end_time'], '10:30');
    });

    test('create tanpa tanggal membuang blok jam', () async {
      await env.tasks.create(
        const TaskDraft(title: 'A', startTime: '09:00', endTime: '10:30'),
      );
      final Task task = (await env.allTasks()).single;
      expect(task.startTime, isNull);
      expect(task.endTime, isNull);
    });

    test('jam selesai tanpa jam mulai tidak disimpan', () async {
      await env.tasks.create(
        const TaskDraft(title: 'A', dueDate: '2026-12-09', endTime: '10:30'),
      );
      final Task task = (await env.allTasks()).single;
      expect(task.startTime, isNull);
      expect(task.endTime, isNull);
    });

    test('jam mulai saja boleh disimpan', () async {
      await env.tasks.create(
        const TaskDraft(title: 'A', dueDate: '2026-12-09', startTime: '09:00'),
      );
      final Task task = (await env.allTasks()).single;
      expect(task.startTime, '09:00');
      expect(task.endTime, isNull);
    });

    test('update mengganti dan mengosongkan blok jam sesuai draf', () async {
      final String id = await env.tasks.create(
        const TaskDraft(title: 'A', dueDate: '2026-12-09'),
      );
      await setBlock(id, '09:00', '10:30');

      await env.tasks.update(
        id,
        const TaskDraft(
          title: 'A baru',
          dueDate: '2026-12-10',
          startTime: '13:00',
          endTime: '14:00',
        ),
      );
      Task task = (await env.allTasks()).single;
      expect(task.startTime, '13:00');
      expect(task.endTime, '14:00');
      final Map<String, Object?> payload = jsonDecode(
        (await env.outbox.pending()).last.payloadJson,
      ) as Map<String, Object?>;
      expect(payload['start_time'], '13:00');
      expect(payload['end_time'], '14:00');

      // Tanggal tetap, blok dikosongkan oleh pengguna.
      await env.tasks.update(
        id,
        const TaskDraft(title: 'A baru', dueDate: '2026-12-10'),
      );
      task = (await env.allTasks()).single;
      expect(task.startTime, isNull);
      expect(task.endTime, isNull);
    });

    test('mengosongkan tanggal ikut mengosongkan blok jam', () async {
      final String id = await env.tasks.create(
        const TaskDraft(title: 'A', dueDate: '2026-12-09'),
      );
      await setBlock(id, '09:00', '10:30');
      await env.tasks.update(id, const TaskDraft(title: 'A'));
      final Task task = (await env.allTasks()).single;
      expect(task.startTime, isNull);
      expect(task.endTime, isNull);
      final Map<String, Object?> payload = jsonDecode(
        (await env.outbox.pending()).last.payloadJson,
      ) as Map<String, Object?>;
      expect(payload['due_date'], isNull);
      expect(payload['start_time'], isNull);
      expect(payload['end_time'], isNull);
    });
  });

  group('delete', () {
    test('menandai tugas dan subtugas terhapus, kirim mutasi hapus', () async {
      final String id = await env.tasks.create(const TaskDraft(title: 'A'));
      await env.subtasks.add(id, 'langkah 1');
      await env.tasks.delete(id);

      expect(await env.tasks.watchAll().first, isEmpty);
      expect(await env.subtasks.watchForTask(id).first, isEmpty);
      final List<OutboxEntry> queue = await env.outbox.pending();
      expect(queue.last.entity, 'task');
      expect(queue.last.op, 'delete');
      expect(queue.last.entityId, id);
    });

    test('rencana ikut dihapus bila tugas hidup terakhirnya dihapus', () async {
      await env.db
          .into(env.db.plans)
          .insert(
            PlansCompanion.insert(
              id: 'plan-1',
              title: 'Laporan',
              startDate: '2026-12-03',
              endDate: '2026-12-09',
              minutesPerDay: 120,
              methodKey: 'even_spread',
              createdAt: '2026-12-06T00:00:00.000Z',
              updatedAt: '2026-12-06T00:00:00.000Z',
            ),
          );
      for (final String id in <String>['t1', 't2']) {
        await env.db
            .into(env.db.tasks)
            .insert(
              TasksCompanion.insert(
                id: id,
                title: id,
                createdAt: '2026-12-06T00:00:00.000Z',
                updatedAt: '2026-12-06T00:00:00.000Z',
                planId: const Value('plan-1'),
              ),
            );
      }

      await env.tasks.delete('t1');
      expect(
        (await env.outbox.pending()).where(
          (OutboxEntry e) => e.entity == 'plan',
        ),
        isEmpty,
      );

      await env.tasks.delete('t2');
      final List<OutboxEntry> planMutations = (await env.outbox.pending())
          .where((OutboxEntry e) => e.entity == 'plan')
          .toList();
      expect(planMutations, hasLength(1));
      expect(planMutations.single.op, 'delete');
      final Plan plan = await (env.db.select(env.db.plans)).getSingle();
      expect(plan.isDeleted, isTrue);
    });
  });

  group('subtugas', () {
    test('urutan bertambah dan centang menambah mutasi', () async {
      final String taskId = await env.tasks.create(const TaskDraft(title: 'A'));
      final String s1 = await env.subtasks.add(taskId, 'satu');
      final String s2 = await env.subtasks.add(taskId, 'dua');
      await env.subtasks.setDone(s1, done: true);

      final List<Subtask> list = await env.subtasks.watchForTask(taskId).first;
      expect(list.map((Subtask s) => s.id), <String>[s1, s2]);
      expect(list.map((Subtask s) => s.sortOrder), <int>[0, 1]);
      expect(list.first.done, isTrue);

      final OutboxEntry last = (await env.outbox.pending()).last;
      expect(last.entity, 'subtask');
      final Map<String, Object?> payload =
          jsonDecode(last.payloadJson) as Map<String, Object?>;
      expect(payload['done'], true);
      expect(payload['task_id'], taskId);
    });
  });
}
