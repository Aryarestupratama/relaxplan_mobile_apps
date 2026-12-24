import 'package:drift/drift.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/attachments/data/attachment_repository.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/eisenhower/state/quadrant.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_repeat.dart';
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
              repeatRule: Value(
                dueDate == null ? null : draft.repeat?.rule?.encode(),
              ),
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
      final Task old = await _requireLive(id);
      final String? dueDate = draft.dueDate;
      final ({RepeatRule? rule})? repeat = draft.repeat;
      // Tanpa tanggal tidak ada pengulangan.
      final Value<String?> repeatRule = dueDate == null
          ? const Value<String?>(null)
          : repeat == null
          ? old.dueDate == dueDate
                ? const Value<String?>.absent()
                : Value<String?>(
                    TaskRepeat.moved(
                      previous: old.repeatRule,
                      previousDueDate: old.dueDate,
                    ),
                  )
          : Value<String?>(
              TaskRepeat.edited(
                rule: repeat.rule,
                previous: old.repeatRule,
                previousDueDate: old.dueDate,
                dueDate: dueDate,
              ),
            );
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
          repeatRule: repeatRule,
          updatedAt: Value(_now()),
        ),
      );
      await _enqueueUpsert(id);
      final TaskSeriesScope? scope = draft.seriesScope;
      if (scope != null) {
        await _updateSeries(old, draft, scope);
      }
    });
  }

  /// Meneruskan isian yang baru berubah pada [old] ke kemunculan lain. Isian
  /// yang tidak diubah dibiarkan agar kekhususan tiap kemunculan tidak hilang.
  /// Aturan pengulangan hanya diteruskan ke depan; riwayat tidak ditulis
  /// ulang.
  Future<void> _updateSeries(
    Task old,
    TaskDraft draft,
    TaskSeriesScope scope,
  ) async {
    final Task saved = await _requireLive(old.id);
    Value<T> changed<T>(T before, T after) =>
        before == after ? Value<T>.absent() : Value<T>(after);
    final TasksCompanion shared = TasksCompanion(
      title: changed(old.title, saved.title),
      description: changed(old.description, saved.description),
      categoryId: changed(old.categoryId, saved.categoryId),
      priority: changed(old.priority, saved.priority),
      dueTime: changed(old.dueTime, saved.dueTime),
      startTime: changed(old.startTime, saved.startTime),
      endTime: changed(old.endTime, saved.endTime),
      estimateMinutes: changed(old.estimateMinutes, saved.estimateMinutes),
      reminderOffsets: changed(old.reminderOffsets, saved.reminderOffsets),
    );
    final ({RepeatRule? rule})? repeat = draft.repeat;
    final bool ruleChanged =
        repeat != null &&
        repeat.rule?.encode() != RepeatRule.parse(old.repeatRule)?.encode();
    final ({List<Task> earlier, List<Task> later}) series = await _seriesOf(
      old,
    );
    final List<Task> targets = <Task>[
      if (scope == TaskSeriesScope.all) ...series.earlier,
      ...series.later,
    ];
    for (final Task task in targets) {
      final String? dueDate = task.dueDate;
      final TasksCompanion changes =
          ruleChanged && dueDate != null && series.later.contains(task)
          ? shared.copyWith(
              repeatRule: Value<String?>(
                TaskRepeat.edited(
                  rule: repeat.rule,
                  previous: task.repeatRule,
                  previousDueDate: dueDate,
                  dueDate: dueDate,
                ),
              ),
            )
          : shared;
      if (changes.toColumns(false).isEmpty) {
        continue;
      }
      await (_db.update(_db.tasks)..where((t) => t.id.equals(task.id))).write(
        changes.copyWith(updatedAt: Value(_now())),
      );
      await _enqueueUpsert(task.id);
    }
  }

  /// Kemunculan hidup sebelum dan sesudah [task], dirunut lewat penanda
  /// `from`. Kemunculan yang sudah dihapus tetap dipakai sebagai penghubung.
  Future<({List<Task> earlier, List<Task> later})> _seriesOf(Task task) async {
    final List<Task> rows = await (_db.select(
      _db.tasks,
    )..where((t) => t.repeatRule.isNotNull())).get();
    final Map<String, Task> byId = <String, Task>{
      for (final Task t in rows) t.id: t,
    };
    final Set<String> seen = <String>{task.id};

    final List<Task> earlier = <Task>[];
    Task? cursor = task;
    while (cursor != null) {
      final String? from = TaskRepeat.previousId(cursor.repeatRule);
      cursor = from != null && seen.add(from) ? byId[from] : null;
      if (cursor != null) {
        earlier.add(cursor);
      }
    }

    final List<Task> later = <Task>[];
    final List<String> pending = <String>[task.id];
    while (pending.isNotEmpty) {
      final String parent = pending.removeLast();
      for (final Task t in rows) {
        if (TaskRepeat.previousId(t.repeatRule) == parent && seen.add(t.id)) {
          later.add(t);
          pending.add(t.id);
        }
      }
    }
    bool live(Task t) => !t.isDeleted;
    return (
      earlier: earlier.where(live).toList(),
      later: later.where(live).toList(),
    );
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
      final bool wasDone = task.status == TaskStatus.done;
      if (!wasDone && status == TaskStatus.done) {
        await _createNext(task, now);
      } else if (wasDone && status != TaskStatus.done) {
        await _removeNext(task);
      }
    });
  }

  ({String date, String rule})? _nextOf(Task task) => TaskRepeat.next(
    id: task.id,
    repeatRule: task.repeatRule,
    dueDate: task.dueDate,
    today: FloatingTime.formatDate(_clock().toLocal()),
  );

  Future<List<Task>> _spawnedFrom(String id) async {
    final String marker = TaskRepeat.fromMarker(id);
    final List<Task> repeating =
        await (_db.select(_db.tasks)..where(
              (t) => t.isDeleted.equals(false) & t.repeatRule.isNotNull(),
            ))
            .get();
    return <Task>[
      for (final Task t in repeating)
        if (t.repeatRule?.contains(marker) ?? false) t,
    ];
  }

  /// Tugas berulang yang diselesaikan membuat kemunculan berikutnya, sekali.
  /// Subtugas, lampiran, dan rencana tidak disalin (OQ-P161).
  Future<void> _createNext(Task task, String now) async {
    final ({String date, String rule})? next = _nextOf(task);
    if (next == null || (await _spawnedFrom(task.id)).isNotEmpty) {
      return;
    }
    final String id = _newId();
    await _db
        .into(_db.tasks)
        .insert(
          TasksCompanion.insert(
            id: id,
            title: task.title,
            createdAt: now,
            updatedAt: now,
            description: Value(task.description),
            categoryId: Value(task.categoryId),
            priority: Value(task.priority),
            dueDate: Value(next.date),
            dueTime: Value(task.dueTime),
            startTime: Value(task.startTime),
            endTime: Value(task.endTime),
            estimateMinutes: Value(task.estimateMinutes),
            reminderOffsets: Value(task.reminderOffsets),
            repeatRule: Value(next.rule),
            isImportant: Value(task.isImportant),
            isUrgent: Value(task.isUrgent),
          ),
        );
    await _enqueueUpsert(id);
  }

  /// Batal selesai: buang kemunculan lanjutan yang belum disentuh.
  Future<void> _removeNext(Task task) async {
    for (final Task spawned in await _spawnedFrom(task.id)) {
      final List<Subtask> subtasks = await (_db.select(
        _db.subtasks,
      )..where((s) => s.taskId.equals(spawned.id))).get();
      final bool untouched =
          spawned.status == TaskStatus.todo &&
          spawned.title == task.title &&
          spawned.description == task.description &&
          spawned.dueTime == task.dueTime &&
          subtasks.isEmpty;
      if (untouched) {
        await delete(spawned.id);
      }
    }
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
