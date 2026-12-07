import 'package:drift/drift.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/tasks/data/task_sync_mapper.dart';

/// Subtugas (checklist) milik tugas. Aturan sama dengan [TaskRepository]:
/// tulis lokal dan `outbox` dalam satu transaksi (RULE-P034).
class SubtaskRepository {
  SubtaskRepository(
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

  Stream<List<Subtask>> watchForTask(String taskId) {
    return (_db.select(_db.subtasks)
          ..where((s) => s.taskId.equals(taskId) & s.isDeleted.equals(false))
          ..orderBy(<OrderClauseGenerator<$SubtasksTable>>[
            (s) => OrderingTerm.asc(s.sortOrder),
          ]))
        .watch();
  }

  /// Semua subtugas yang belum dihapus, untuk kemajuan di kartu tugas.
  Stream<List<Subtask>> watchAll() {
    return (_db.select(_db.subtasks)
          ..where((s) => s.isDeleted.equals(false))
          ..orderBy(<OrderClauseGenerator<$SubtasksTable>>[
            (s) => OrderingTerm.asc(s.sortOrder),
          ]))
        .watch();
  }

  /// Jumlah subtugas hidup milik [taskId].
  Future<int> countForTask(String taskId) async {
    final Expression<int> count = _db.subtasks.id.count();
    final TypedResult row =
        await (_db.selectOnly(_db.subtasks)
              ..addColumns(<Expression<Object>>[count])
              ..where(
                _db.subtasks.taskId.equals(taskId) &
                    _db.subtasks.isDeleted.equals(false),
              ))
            .getSingle();
    return row.read(count) ?? 0;
  }

  /// Menambah subtugas di urutan terakhir dan mengembalikan ID-nya. Batas
  /// jumlah (maks. 20) dijaga layar dan server.
  Future<String> add(String taskId, String title) {
    return _db.transaction(() async {
      final String id = _newId();
      final String now = _now();
      final Expression<int> maxOrder = _db.subtasks.sortOrder.max();
      final TypedResult row =
          await (_db.selectOnly(_db.subtasks)
                ..addColumns(<Expression<Object>>[maxOrder])
                ..where(_db.subtasks.taskId.equals(taskId)))
              .getSingle();
      final int next = (row.read(maxOrder) ?? -1) + 1;
      await _db
          .into(_db.subtasks)
          .insert(
            SubtasksCompanion.insert(
              id: id,
              taskId: taskId,
              title: title.trim(),
              sortOrder: Value(next),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _enqueueUpsert(id);
      return id;
    });
  }

  Future<void> setDone(String id, {required bool done}) {
    return _write(id, SubtasksCompanion(done: Value(done)));
  }

  Future<void> rename(String id, String title) {
    return _write(id, SubtasksCompanion(title: Value(title.trim())));
  }

  Future<void> delete(String id) {
    return _db.transaction(() async {
      await (_db.update(_db.subtasks)..where((s) => s.id.equals(id))).write(
        SubtasksCompanion(
          isDeleted: const Value(true),
          updatedAt: Value(_now()),
        ),
      );
      await _outbox.enqueue(
        entity: SyncEntity.subtask,
        op: SyncOp.delete,
        entityId: id,
      );
    });
  }

  Future<void> _write(String id, SubtasksCompanion changes) {
    return _db.transaction(() async {
      await (_db.update(_db.subtasks)..where((s) => s.id.equals(id))).write(
        changes.copyWith(updatedAt: Value(_now())),
      );
      await _enqueueUpsert(id);
    });
  }

  Future<void> _enqueueUpsert(String id) async {
    final Subtask subtask = await (_db.select(
      _db.subtasks,
    )..where((s) => s.id.equals(id))).getSingle();
    await _outbox.enqueue(
      entity: SyncEntity.subtask,
      op: SyncOp.upsert,
      entityId: id,
      data: subtaskSyncData(subtask),
    );
  }
}
