import 'package:drift/drift.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';

/// Baca dan tulis catatan (RULE-P022, RULE-P034). Tambah dan ubah isi menyusul
/// di TASK-P093.
class NoteRepository {
  NoteRepository(this._db, this._outbox, {required this._clock});

  final AppDatabase _db;
  final Outbox _outbox;
  final DateTime Function() _clock;

  Stream<List<Note>> watchAll() {
    return (_db.select(_db.notes)
          ..where((n) => n.isDeleted.equals(false))
          ..orderBy(<OrderClauseGenerator<$NotesTable>>[
            (n) => OrderingTerm.desc(n.noteDate),
            (n) => OrderingTerm.desc(n.updatedAt),
          ]))
        .watch();
  }

  Future<void> setPinned(String id, {required bool pinned}) =>
      _write(id, NotesCompanion(isPinned: Value(pinned)), SyncOp.upsert);

  Future<void> delete(String id) =>
      _write(id, const NotesCompanion(isDeleted: Value(true)), SyncOp.delete);

  Future<void> _write(String id, NotesCompanion change, SyncOp op) {
    return _db.transaction(() async {
      final String now = _clock().toUtc().toIso8601String();
      await (_db.update(_db.notes)..where((n) => n.id.equals(id))).write(
        change.copyWith(updatedAt: Value(now)),
      );
      final Note? row = await (_db.select(
        _db.notes,
      )..where((n) => n.id.equals(id))).getSingleOrNull();
      if (row == null) {
        return;
      }
      await _outbox.enqueue(
        entity: SyncEntity.note,
        op: op,
        entityId: id,
        data: op == SyncOp.delete
            ? null
            : <String, Object?>{
                'task_id': row.taskId,
                'category_id': row.categoryId,
                'note_date': row.noteDate,
                'topic': row.topic,
                'body': row.body,
                'understanding': row.understanding,
                'is_pinned': row.isPinned,
                'client_updated_at': row.updatedAt,
              },
      );
    });
  }
}
