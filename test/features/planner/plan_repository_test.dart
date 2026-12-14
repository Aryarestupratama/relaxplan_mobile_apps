import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/planner/data/applied_plan.dart';
import 'package:relaxplan/features/planner/data/plan_draft.dart';
import 'package:relaxplan/features/planner/data/plan_repository.dart';
import 'package:relaxplan/features/tasks/data/task_repository.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Outbox yang gagal pada pemanggilan ke-[failAt] (mulai dari 1), untuk
/// menguji bahwa Terapkan semua-atau-tidak-sama-sekali.
class _FailingOutbox extends Outbox {
  _FailingOutbox(super.db, {required super.newId, required super.clock});

  int failAt = 0;
  int _calls = 0;

  @override
  Future<void> enqueue({
    required SyncEntity entity,
    required SyncOp op,
    required String entityId,
    Map<String, Object?>? data,
  }) {
    _calls++;
    if (failAt != 0 && _calls == failAt) {
      throw StateError('antrean gagal');
    }
    return super.enqueue(
      entity: entity,
      op: op,
      entityId: entityId,
      data: data,
    );
  }
}

class _Env {
  _Env() : db = AppDatabase(NativeDatabase.memory()) {
    outbox = _FailingOutbox(db, newId: _id, clock: _clock);
    plans = PlanRepository(db, outbox, newId: _id, clock: _clock);
    tasks = TaskRepository(db, outbox, newId: _id, clock: _clock);
  }

  final AppDatabase db;
  late final _FailingOutbox outbox;
  late final PlanRepository plans;
  late final TaskRepository tasks;

  int _counter = 0;
  DateTime now = DateTime.utc(2026, 12, 6, 9, 30);

  String _id() => 'id-${++_counter}';
  DateTime _clock() => now;

  Future<List<Task>> allTasks() => (db.select(
    db.tasks,
  )..orderBy([(t) => OrderingTerm.asc(t.planPart)])).get();
  Future<List<Plan>> allPlans() => db.select(db.plans).get();
  Future<List<OutboxEntry>> queue() => outbox.pending();
}

const PlanDraft _draft = PlanDraft(
  title: 'Laporan Praktikum',
  categoryId: 'cat-1',
  startDate: '2026-12-06',
  endDate: '2026-12-08',
  minutesPerDay: 60,
  skipWeekdays: '7',
  methodKey: 'even_spread',
  aiText: true,
  parts: <PlanPartDraft>[
    PlanPartDraft(
      date: '2026-12-06',
      portionPercent: 34,
      minutes: 60,
      title: 'Kerangka',
      description: 'Mulai dari daftar bagian.',
    ),
    PlanPartDraft(
      date: '2026-12-07',
      portionPercent: 33,
      minutes: 60,
      title: 'Isi',
      description: null,
    ),
    PlanPartDraft(
      date: '2026-12-08',
      portionPercent: 33,
      minutes: 60,
      title: 'Rapikan',
      description: null,
    ),
  ],
);

Map<String, Object?> _payload(OutboxEntry entry) =>
    (jsonDecode(entry.payloadJson) as Map<String, dynamic>)
        .cast<String, Object?>();

void main() {
  late _Env env;

  setUp(() => env = _Env());
  tearDown(() => env.db.close());

  group('apply', () {
    test('membuat satu rencana dan semua tugasnya', () async {
      final AppliedPlan applied = await env.plans.apply(_draft);

      final List<Plan> plans = await env.allPlans();
      expect(plans, hasLength(1));
      final Plan plan = plans.single;
      expect(plan.id, applied.planId);
      expect(plan.title, 'Laporan Praktikum');
      expect(plan.categoryId, 'cat-1');
      expect(plan.startDate, '2026-12-06');
      expect(plan.endDate, '2026-12-08');
      expect(plan.minutesPerDay, 60);
      expect(plan.skipWeekdays, '7');
      expect(plan.methodKey, 'even_spread');
      expect(plan.aiText, isTrue);
      expect(plan.isDeleted, isFalse);

      final List<Task> tasks = await env.allTasks();
      expect(tasks, hasLength(3));
      expect(applied.taskIds, tasks.map((Task t) => t.id).toList());
      expect(applied.taskCount, 3);
      expect(applied.parts.map((AppliedPart p) => p.date).toList(), <String>[
        '2026-12-06',
        '2026-12-07',
        '2026-12-08',
      ]);
      expect(applied.parts.map((AppliedPart p) => p.title).toList(), <String>[
        'Kerangka',
        'Isi',
        'Rapikan',
      ]);
      expect(applied.appliedAt, env.now);

      final Task first = tasks.first;
      expect(first.planId, plan.id);
      expect(first.planPart, 1);
      expect(first.portionPercent, 34);
      expect(first.source, TaskSource.ai);
      expect(first.title, 'Kerangka');
      expect(first.description, 'Mulai dari daftar bagian.');
      expect(first.categoryId, 'cat-1');
      expect(first.dueDate, '2026-12-06');
      expect(first.dueTime, isNull);
      expect(first.estimateMinutes, 60);
      expect(first.status, TaskStatus.todo);
      expect(first.priority, TaskPriority.medium);
      expect(tasks.map((Task t) => t.planPart).toList(), <int?>[1, 2, 3]);
      expect(tasks[1].description, isNull);
    });

    test('antrean: rencana lebih dulu, lalu tugas berurutan', () async {
      final AppliedPlan applied = await env.plans.apply(_draft);

      final List<OutboxEntry> queue = await env.queue();
      expect(queue, hasLength(4));
      expect(queue.map((OutboxEntry e) => e.entity).toList(), <String>[
        'plan',
        'task',
        'task',
        'task',
      ]);
      expect(queue.every((OutboxEntry e) => e.op == 'upsert'), isTrue);
      expect(queue.first.entityId, applied.planId);
      expect(
        queue.skip(1).map((OutboxEntry e) => e.entityId).toList(),
        applied.taskIds,
      );

      final Map<String, Object?> plan = _payload(queue.first);
      expect(plan['title'], 'Laporan Praktikum');
      expect(plan['start_date'], '2026-12-06');
      expect(plan['end_date'], '2026-12-08');
      expect(plan['minutes_per_day'], 60);
      expect(plan['skip_weekdays'], '7');
      expect(plan['method_key'], 'even_spread');
      expect(plan['ai_text'], true);

      final Map<String, Object?> task = _payload(queue[2]);
      expect(task['plan_id'], applied.planId);
      expect(task['plan_part'], 2);
      expect(task['portion_percent'], 33);
      expect(task['source'], 'ai');
      expect(task['due_date'], '2026-12-07');
      expect(task['estimate_minutes'], 60);
    });

    test('gagal di tengah antrean: tidak ada yang tertulis', () async {
      env.outbox.failAt = 3;

      await expectLater(env.plans.apply(_draft), throwsStateError);

      expect(await env.allPlans(), isEmpty);
      expect(await env.allTasks(), isEmpty);
      expect(await env.queue(), isEmpty);
    });
  });

  group('undo', () {
    test('menghapus semua tugas dan rencana, mengantrekan hapus', () async {
      final AppliedPlan applied = await env.plans.apply(_draft);
      await env.db
          .into(env.db.subtasks)
          .insert(
            SubtasksCompanion.insert(
              id: 'sub-1',
              taskId: applied.taskIds.first,
              title: 'Daftar bagian',
              createdAt: '2026-12-06T09:30:00.000Z',
              updatedAt: '2026-12-06T09:30:00.000Z',
            ),
          );
      env.now = DateTime.utc(2026, 12, 6, 9, 30, 5);

      final PlanUndoResult result = await env.plans.undo(applied.planId);

      expect(result, PlanUndoResult.undone);
      expect((await env.allTasks()).every((Task t) => t.isDeleted), isTrue);
      final Plan plan = (await env.allPlans()).single;
      expect(plan.isDeleted, isTrue);
      expect(plan.updatedAt, '2026-12-06T09:30:05.000Z');
      final Subtask sub = await env.db.select(env.db.subtasks).getSingle();
      expect(sub.isDeleted, isTrue);

      final List<OutboxEntry> queue = await env.queue();
      final List<OutboxEntry> deletes = queue
          .where((OutboxEntry e) => e.op == 'delete')
          .toList();
      expect(deletes.map((OutboxEntry e) => e.entity).toList(), <String>[
        'task',
        'task',
        'task',
        'plan',
      ]);
      expect(deletes.last.entityId, applied.planId);
      // Mutasi upsert awal tetap di depan hapus (urutan antrean terjaga).
      expect(queue.first.op, 'upsert');
      expect(queue.first.seq, lessThan(deletes.first.seq));
    });

    test(
      'ada tugas yang sudah berubah status: tidak ada yang dihapus',
      () async {
        final AppliedPlan applied = await env.plans.apply(_draft);
        await env.tasks.setStatus(applied.taskIds[1], TaskStatus.done);
        final int queued = (await env.queue()).length;

        final PlanUndoResult result = await env.plans.undo(applied.planId);

        expect(result, PlanUndoResult.blocked);
        expect((await env.allTasks()).where((Task t) => t.isDeleted), isEmpty);
        expect((await env.allPlans()).single.isDeleted, isFalse);
        expect(await env.queue(), hasLength(queued));
      },
    );

    test('tugas yang sudah dihapus sendiri tidak dihapus dua kali', () async {
      final AppliedPlan applied = await env.plans.apply(_draft);
      await env.tasks.delete(applied.taskIds.first);
      final int queued = (await env.queue()).length;

      final PlanUndoResult result = await env.plans.undo(applied.planId);

      expect(result, PlanUndoResult.undone);
      final List<OutboxEntry> queue = await env.queue();
      // Dua tugas hidup + rencana = tiga hapus baru.
      expect(queue.length - queued, 3);
      expect(queue.skip(queued).map((OutboxEntry e) => e.op).toSet(), <String>{
        'delete',
      });
    });

    test('rencana yang sudah tidak ada: tidak ada yang dibatalkan', () async {
      final AppliedPlan applied = await env.plans.apply(_draft);
      await env.plans.undo(applied.planId);
      final int queued = (await env.queue()).length;

      final PlanUndoResult again = await env.plans.undo(applied.planId);

      expect(again, PlanUndoResult.nothingToUndo);
      expect(await env.queue(), hasLength(queued));
      expect(await env.plans.undo('tidak-ada'), PlanUndoResult.nothingToUndo);
    });

    test('gagal di tengah antrean: tidak ada yang berubah', () async {
      final AppliedPlan applied = await env.plans.apply(_draft);
      final int queued = (await env.queue()).length;
      // Pemanggilan ke-(4 + 2) = hapus tugas kedua.
      env.outbox.failAt = 6;

      await expectLater(env.plans.undo(applied.planId), throwsStateError);

      expect((await env.allTasks()).where((Task t) => t.isDeleted), isEmpty);
      expect((await env.allPlans()).single.isDeleted, isFalse);
      expect(await env.queue(), hasLength(queued));
    });
  });
}
