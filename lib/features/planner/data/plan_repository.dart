import 'package:drift/drift.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/planner/data/applied_plan.dart';
import 'package:relaxplan/features/planner/data/plan_draft.dart';
import 'package:relaxplan/features/planner/data/plan_sync_mapper.dart';
import 'package:relaxplan/features/tasks/data/task_sync_mapper.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Terapkan dan Batalkan hasil Bagi dengan AI (FR-P015, RULE-P085).
///
/// Setiap tulis berupa satu transaksi yang menulis baris lokal dan baris
/// `outbox` sekaligus (RULE-P034): semua berhasil atau tidak sama sekali.
class PlanRepository {
  PlanRepository(
    this._db,
    this._outbox, {
    required this._newId,
    required this._clock,
  });

  final AppDatabase _db;
  final Outbox _outbox;
  final String Function() _newId;
  final DateTime Function() _clock;

  String _now() => _clock().toUtc().toIso8601String();

  /// Judul rencana ("Bagian dari: ..." di Detail tugas); null bila tidak ada
  /// atau sudah dihapus.
  Stream<String?> watchTitle(String id) =>
      (_db.select(_db.plans)
            ..where((p) => p.id.equals(id) & p.isDeleted.equals(false)))
          .watchSingleOrNull()
          .map((Plan? plan) => plan?.title);

  /// Membuat satu rencana dan seluruh tugasnya (`source = ai`, `plan_id`,
  /// `plan_part`, `portion_percent`, tenggat tanggal saja) dalam satu
  /// transaksi. Mutasi rencana masuk antrean lebih dulu dari tugasnya
  /// (induk sebelum anak, RULE-P035).
  Future<AppliedPlan> apply(PlanDraft draft) {
    return _db.transaction(() async {
      final DateTime appliedAt = _clock();
      final String now = _now();
      final String planId = _newId();

      await _db
          .into(_db.plans)
          .insert(
            PlansCompanion.insert(
              id: planId,
              title: draft.title,
              startDate: draft.startDate,
              endDate: draft.endDate,
              minutesPerDay: draft.minutesPerDay,
              methodKey: draft.methodKey,
              createdAt: now,
              updatedAt: now,
              categoryId: Value(draft.categoryId),
              skipWeekdays: Value(draft.skipWeekdays),
              aiText: Value(draft.aiText),
            ),
          );
      final Plan plan = await (_db.select(
        _db.plans,
      )..where((p) => p.id.equals(planId))).getSingle();
      await _outbox.enqueue(
        entity: SyncEntity.plan,
        op: SyncOp.upsert,
        entityId: planId,
        data: planSyncData(plan),
      );

      final List<String> taskIds = <String>[];
      for (int i = 0; i < draft.parts.length; i++) {
        final PlanPartDraft part = draft.parts[i];
        final String taskId = _newId();
        await _db
            .into(_db.tasks)
            .insert(
              TasksCompanion.insert(
                id: taskId,
                title: part.title,
                createdAt: now,
                updatedAt: now,
                description: Value(part.description),
                categoryId: Value(draft.categoryId),
                planId: Value(planId),
                planPart: Value(i + 1),
                portionPercent: Value(part.portionPercent),
                source: const Value(TaskSource.ai),
                dueDate: Value(part.date),
                dueTime: Value(part.endTime),
                startTime: Value(part.startTime),
                endTime: Value(part.endTime),
                reminderOffsets: Value(draft.reminderOffsets),
                estimateMinutes: Value(part.minutes),
              ),
            );
        final Task task = await (_db.select(
          _db.tasks,
        )..where((t) => t.id.equals(taskId))).getSingle();
        await _outbox.enqueue(
          entity: SyncEntity.task,
          op: SyncOp.upsert,
          entityId: taskId,
          data: taskSyncData(task),
        );
        taskIds.add(taskId);
      }

      return AppliedPlan(
        planId: planId,
        taskIds: List<String>.unmodifiable(taskIds),
        appliedAt: appliedAt,
        parts: List<AppliedPart>.unmodifiable(<AppliedPart>[
          for (final PlanPartDraft part in draft.parts)
            AppliedPart(
              date: part.date,
              title: part.title,
              startTime: part.startTime,
              endTime: part.endTime,
            ),
        ]),
      );
    });
  }

  /// Menghapus seluruh tugas dari rencana [planId] dan rencananya dalam satu
  /// transaksi. Tidak menghapus apa pun bila ada tugas yang statusnya sudah
  /// bukan Belum, supaya pekerjaan yang sudah ditandai tidak ikut hilang
  /// (Architecture 6.2 langkah 4).
  ///
  /// Mutasi `delete` selalu masuk antrean, juga bila mutasi `upsert`-nya
  /// belum terkirim: server menganggap hapus pada baris yang belum ada
  /// berhasil, dan urutan antrean menjaga hasil akhirnya (RULE-P035).
  Future<PlanUndoResult> undo(String planId) {
    return _db.transaction(() async {
      final List<Task> live =
          await (_db.select(_db.tasks)..where(
                (t) => t.planId.equals(planId) & t.isDeleted.equals(false),
              ))
              .get();
      if (live.any((Task t) => t.status != TaskStatus.todo)) {
        return PlanUndoResult.blocked;
      }

      final String now = _now();
      for (final Task task in live) {
        await (_db.update(_db.tasks)..where((t) => t.id.equals(task.id))).write(
          TasksCompanion(isDeleted: const Value(true), updatedAt: Value(now)),
        );
        await (_db.update(
          _db.subtasks,
        )..where((s) => s.taskId.equals(task.id))).write(
          SubtasksCompanion(
            isDeleted: const Value(true),
            updatedAt: Value(now),
          ),
        );
        await _outbox.enqueue(
          entity: SyncEntity.task,
          op: SyncOp.delete,
          entityId: task.id,
        );
      }

      final Plan? plan =
          await (_db.select(_db.plans)
                ..where((p) => p.id.equals(planId) & p.isDeleted.equals(false)))
              .getSingleOrNull();
      if (plan != null) {
        await (_db.update(_db.plans)..where((p) => p.id.equals(planId))).write(
          PlansCompanion(isDeleted: const Value(true), updatedAt: Value(now)),
        );
        await _outbox.enqueue(
          entity: SyncEntity.plan,
          op: SyncOp.delete,
          entityId: planId,
        );
      }

      return live.isEmpty && plan == null
          ? PlanUndoResult.nothingToUndo
          : PlanUndoResult.undone;
    });
  }
}
