import 'package:drift/drift.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/attachments/data/attachment_repository.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/notes/data/note_draft.dart';

/// Baca dan tulis catatan (RULE-P022, RULE-P034).
class NoteRepository {
  NoteRepository(
    this._db,
    this._outbox, {
    required this._clock,
    required this._newId,
  });

  final AppDatabase _db;
  final Outbox _outbox;
  final DateTime Function() _clock;
  final String Function() _newId;

  /// Satu catatan (untuk layar ubah); null bila tidak ada atau sudah dihapus.
  Stream<Note?> watchById(String id) {
    return (_db.select(_db.notes)
          ..where((n) => n.id.equals(id) & n.isDeleted.equals(false)))
        .watchSingleOrNull();
  }

  /// Membuat catatan: baris lokal dan antrean dalam satu transaksi
  /// (RULE-P034). Mengembalikan ID baru.
  Future<String> create(NoteDraft draft) {
    return _db.transaction(() async {
      final String id = _newId();
      final String now = _clock().toUtc().toIso8601String();
      await _db
          .into(_db.notes)
          .insert(
            NotesCompanion.insert(
              id: id,
              noteDate: draft.noteDate,
              topic: draft.topic.trim(),
              createdAt: now,
              updatedAt: now,
              taskId: Value(draft.taskId),
              categoryId: Value(draft.categoryId),
              body: Value(_blankToNull(draft.body)),
              understanding: Value(draft.understanding),
            ),
          );
      await _enqueueUpsert(id);
      return id;
    });
  }

  /// Mengubah isi catatan; sematan tidak berubah.
  Future<void> update(String id, NoteDraft draft) {
    return _write(
      id,
      NotesCompanion(
        noteDate: Value(draft.noteDate),
        topic: Value(draft.topic.trim()),
        taskId: Value(draft.taskId),
        categoryId: Value(draft.categoryId),
        body: Value(_blankToNull(draft.body)),
        understanding: Value(draft.understanding),
      ),
      SyncOp.upsert,
    );
  }

  /// Menghubungkan catatan ke [taskId], atau melepasnya bila [linked] false
  /// (FR-P004a). Catatan yang sudah dihapus, atau yang sudah berpindah ke
  /// tugas lain saat akan dilepas, dibiarkan.
  Future<void> setTaskLink(
    String noteId, {
    required String taskId,
    required bool linked,
  }) {
    return _db.transaction(() async {
      final Note? note =
          await (_db.select(_db.notes)..where(
                (n) => n.id.equals(noteId) & n.isDeleted.equals(false),
              ))
              .getSingleOrNull();
      if (note == null || (!linked && note.taskId != taskId)) {
        return;
      }
      await _write(
        noteId,
        NotesCompanion(taskId: Value(linked ? taskId : null)),
        SyncOp.upsert,
      );
    });
  }

  static String? _blankToNull(String? value) {
    final String? trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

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

  Future<void> delete(String id) {
    return _db.transaction(() async {
      await _write(
        id,
        const NotesCompanion(isDeleted: Value(true)),
        SyncOp.delete,
      );
      await dropOwnerAttachments(_db, AttachmentOwner.note, id);
    });
  }

  Future<void> _write(String id, NotesCompanion change, SyncOp op) {
    return _db.transaction(() async {
      final String now = _clock().toUtc().toIso8601String();
      await (_db.update(_db.notes)..where((n) => n.id.equals(id))).write(
        change.copyWith(updatedAt: Value(now)),
      );
      await _enqueue(id, op);
    });
  }

  Future<void> _enqueueUpsert(String id) => _enqueue(id, SyncOp.upsert);

  Future<void> _enqueue(String id, SyncOp op) async {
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
  }
}
