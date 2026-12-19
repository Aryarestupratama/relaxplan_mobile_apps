import 'package:drift/drift.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/attachments/data/attachment_repository.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/eisenhower/state/quadrant.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_sync_mapper.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Tugas tidak ada atau sudah dihapus.
class TaskNotFoundException implements Exception {
  const TaskNotFoundException();

  @override
  String toString() => 'TaskNotFoundException';
}

/// Satu-satunya pintu baca dan tulis tugas (RULE-P022, RULE-P034).
///
/// Setiap tulis menulis baris lokal dan baris `outbox` dalam satu transaksi.
class TaskRepository {
  TaskRepository(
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

  /// Semua tugas yang belum dihapus.
  Stream<List<Task>> watchAll() {
    return (_db.select(_db.tasks)
          ..where((t) => t.isDeleted.equals(false))
          ..orderBy(<OrderClauseGenerator<$TasksTable>>[
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch();
  }

  /// Tugas belum selesai yang punya tenggat; bahan pengingat (TASK-P040).
  Future<List<Task>> listOpenWithDueDate() {
    return (_db.select(_db.tasks)..where(
          (t) =>
              t.isDeleted.equals(false) &
              t.status.isNotValue(TaskStatus.done) &
              t.dueDate.isNotNull(),
        ))
        .get();
  }

  Stream<Task?> watchById(String id) {
    return (_db.select(_db.tasks)
          ..where((t) => t.id.equals(id) & t.isDeleted.equals(false)))
        .watchSingleOrNull();
  }

  /// Membuat tugas dan mengembalikan ID-nya.
  Future<String> create(TaskDraft draft) {
    return _db.transaction(() async {
      final String id = _newId();
      final String now = _now();
      final String? dueDate = draft.dueDate;
      // Penilaian hanya berarti bila lengkap; tugas yang dinilai saat dibuat
      // mendapat prioritas turunan dari kuadran (FR-P040a).
      bool? important;
      bool? urgent;
      int priority = draft.priority;
      final bool? draftImportant = draft.isImportant;
      final bool? draftUrgent = draft.isUrgent;
      if (draftImportant != null && draftUrgent != null) {
        important = draftImportant;
        urgent = draftUrgent;
        priority = priorityFromQuadrant(
          quadrantFrom(important: draftImportant, urgent: draftUrgent),
        );
      }
      await _db
          .into(_db.tasks)
          .insert(
            TasksCompanion.insert(
              id: id,
              title: draft.title.trim(),
              createdAt: now,
              updatedAt: now,
              description: Value(_blankToNull(draft.description)),
              categoryId: Value(draft.categoryId),
              priority: Value(priority),
              dueDate: Value(dueDate),
              dueTime: Value(dueDate == null ? null : draft.dueTime),
              startTime: Value(_blockStart(draft)),
              endTime: Value(_blockEnd(draft)),
              estimateMinutes: Value(draft.estimateMinutes),
              reminderOffsets: Value(_reminderFor(draft)),
              isImportant: Value(important),
              isUrgent: Value(urgent),
            ),
          );
      await _enqueueUpsert(id);
      // Induk lebih dulu, lalu anak (RULE-P035); semuanya satu transaksi.
      int order = 0;
      for (final String title in draft.subtasks) {
        final String trimmed = title.trim();
        if (trimmed.isEmpty) {
          continue;
        }
        final String subtaskId = _newId();
        await _db
            .into(_db.subtasks)
            .insert(
              SubtasksCompanion.insert(
                id: subtaskId,
                taskId: id,
                title: trimmed,
                sortOrder: Value(order),
                createdAt: now,
                updatedAt: now,
              ),
            );
        order += 1;
        final Subtask subtask = await (_db.select(
          _db.subtasks,
        )..where((s) => s.id.equals(subtaskId))).getSingle();
        await _outbox.enqueue(
          entity: SyncEntity.subtask,
          op: SyncOp.upsert,
          entityId: subtaskId,
          data: subtaskSyncData(subtask),
        );
      }
      return id;
    });
  }

  /// Mengganti isian tugas dengan [draft].
  Future<void> update(String id, TaskDraft draft) {
    return _db.transaction(() async {
      await _requireLive(id);
      final String? dueDate = draft.dueDate;
      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(
          title: Value(draft.title.trim()),
          description: Value(_blankToNull(draft.description)),
          categoryId: Value(draft.categoryId),
          priority: Value(draft.priority),
          dueDate: Value(dueDate),
          dueTime: Value(dueDate == null ? null : draft.dueTime),
          // Blok jam butuh tanggal dan jam selesai butuh jam mulai (server
          // menolak sebaliknya); keduanya selalu ditulis berpasangan.
          startTime: Value(_blockStart(draft)),
          endTime: Value(_blockEnd(draft)),
          estimateMinutes: Value(draft.estimateMinutes),
          reminderOffsets: Value(_reminderFor(draft)),
          updatedAt: Value(_now()),
        ),
      );
      await _enqueueUpsert(id);
    });
  }

  /// Menyimpan penilaian Penting dan Mendesak dan menurunkan prioritas level
  /// dari kuadrannya (FR-P040a, FR-P040b). Tenggat tidak disentuh. Satu
  /// transaksi bersama antrean (RULE-P034).
  Future<void> setAssessment(
    String id, {
    required bool important,
    required bool urgent,
  }) {
    return _db.transaction(() async {
      await _requireLive(id);
      final Quadrant quadrant = quadrantFrom(
        important: important,
        urgent: urgent,
      );
      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(
          isImportant: Value(important),
          isUrgent: Value(urgent),
          priority: Value(priorityFromQuadrant(quadrant)),
          updatedAt: Value(_now()),
        ),
      );
      await _enqueueUpsert(id);
    });
  }

  /// Mengubah status. Selesai mengisi `completed_at`; kembali ke Belum atau
  /// Dikerjakan mengosongkannya (Schema ENT-P03).
  Future<void> setStatus(String id, int status) {
    return _db.transaction(() async {
      final Task task = await _requireLive(id);
      final String now = _now();
      final String? completedAt = status == TaskStatus.done
          ? (task.completedAt ?? now)
          : null;
      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(
          status: Value(status),
          completedAt: Value(completedAt),
          updatedAt: Value(now),
        ),
      );
      await _enqueueUpsert(id);
    });
  }

  /// Menandai tugas dan subtugasnya terhapus lalu mengirim mutasi hapus.
  /// Rencana induk ikut ditandai hapus bila tidak ada tugas hidup tersisa
  /// (Schema 4).
  Future<void> delete(String id) {
    return _db.transaction(() async {
      final Task task = await _requireLive(id);
      final String now = _now();
      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(isDeleted: const Value(true), updatedAt: Value(now)),
      );
      await (_db.update(_db.subtasks)..where((s) => s.taskId.equals(id))).write(
        SubtasksCompanion(isDeleted: const Value(true), updatedAt: Value(now)),
      );
      await _outbox.enqueue(
        entity: SyncEntity.task,
        op: SyncOp.delete,
        entityId: id,
      );
      await dropOwnerAttachments(_db, AttachmentOwner.task, id);

      final String? planId = task.planId;
      if (planId != null) {
        final List<Task> remaining =
            await (_db.select(_db.tasks)..where(
                  (t) => t.planId.equals(planId) & t.isDeleted.equals(false),
                ))
                .get();
        if (remaining.isEmpty) {
          await (_db.update(
            _db.plans,
          )..where((p) => p.id.equals(planId))).write(
            PlansCompanion(isDeleted: const Value(true), updatedAt: Value(now)),
          );
          await _outbox.enqueue(
            entity: SyncEntity.plan,
            op: SyncOp.delete,
            entityId: planId,
          );
        }
      }
    });
  }

  Future<Task> _requireLive(String id) async {
    final Task? task =
        await (_db.select(_db.tasks)
              ..where((t) => t.id.equals(id) & t.isDeleted.equals(false)))
            .getSingleOrNull();
    if (task == null) {
      throw const TaskNotFoundException();
    }
    return task;
  }

  Future<void> _enqueueUpsert(String id) async {
    final Task task = await (_db.select(
      _db.tasks,
    )..where((t) => t.id.equals(id))).getSingle();
    await _outbox.enqueue(
      entity: SyncEntity.task,
      op: SyncOp.upsert,
      entityId: id,
      data: taskSyncData(task),
    );
  }

  /// Jam mulai blok; kosong bila tenggat kosong (Schema ENT-P03).
  /// Pengingat tugas hanya berarti bila ada tenggat; teks kosong sama dengan
  /// mengikuti pengaturan global.
  static String? _reminderFor(TaskDraft draft) {
    final String? value = draft.reminderOffsets?.trim();
    if (draft.dueDate == null || value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  static String? _blockStart(TaskDraft draft) {
    return draft.dueDate == null ? null : draft.startTime;
  }

  /// Jam selesai blok; kosong bila jam mulai atau tenggat kosong.
  static String? _blockEnd(TaskDraft draft) {
    return _blockStart(draft) == null ? null : draft.endTime;
  }

  static String? _blankToNull(String? value) {
    final String? trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
