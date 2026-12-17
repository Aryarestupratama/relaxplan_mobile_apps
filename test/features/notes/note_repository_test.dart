import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/notes/data/note_draft.dart';
import 'package:relaxplan/features/notes/data/note_repository.dart';

void main() {
  late AppDatabase db;
  late Outbox outbox;
  late NoteRepository repo;
  DateTime now = DateTime.utc(2026, 12, 14, 9);

  setUp(() {
    int counter = 0;
    now = DateTime.utc(2026, 12, 14, 9);
    db = AppDatabase(NativeDatabase.memory());
    outbox = Outbox(db, newId: () => 'm-${++counter}', clock: () => now);
    repo = NoteRepository(
      db,
      outbox,
      clock: () => now,
      newId: () => 'n-${++counter}',
    );
  });
  tearDown(() => db.close());

  Map<String, Object?> payloadOf(OutboxEntry e) =>
      jsonDecode(e.payloadJson) as Map<String, Object?>;

  test('create menulis baris lokal dan antrean sekaligus', () async {
    final String id = await repo.create(
      const NoteDraft(
        noteDate: '2026-12-03',
        topic: '  Hukum I Termodinamika ',
        body: ' Energi tidak hilang. ',
        taskId: 'task-1',
        categoryId: 'cat-1',
        understanding: 2,
      ),
    );
    final Note row = (await db.select(db.notes).get()).single;
    expect(row.id, id);
    expect(row.topic, 'Hukum I Termodinamika');
    expect(row.body, 'Energi tidak hilang.');
    expect(row.noteDate, '2026-12-03');
    expect(row.understanding, 2);
    expect(row.isPinned, isFalse);
    expect(row.createdAt, '2026-12-14T09:00:00.000Z');

    final OutboxEntry entry = (await outbox.pending()).single;
    expect(entry.entity, 'note');
    expect(entry.op, 'upsert');
    expect(entry.entityId, id);
    final Map<String, Object?> payload = payloadOf(entry);
    expect(payload['topic'], 'Hukum I Termodinamika');
    expect(payload['task_id'], 'task-1');
    expect(payload['understanding'], 2);
  });

  test('isi kosong disimpan sebagai null', () async {
    await repo.create(
      const NoteDraft(noteDate: '2026-12-03', topic: 'Topik', body: '   '),
    );
    final Note row = (await db.select(db.notes).get()).single;
    expect(row.body, isNull);
    expect(row.understanding, isNull);
  });

  test('update mengubah isi, mempertahankan sematan, dan mengantre', () async {
    final String id = await repo.create(
      const NoteDraft(noteDate: '2026-12-03', topic: 'Lama', understanding: 1),
    );
    await repo.setPinned(id, pinned: true);
    now = DateTime.utc(2026, 12, 14, 10);
    await repo.update(
      id,
      const NoteDraft(
        noteDate: '2026-12-04',
        topic: 'Baru',
        body: 'Isi',
        categoryId: 'cat-2',
      ),
    );
    final Note row = (await db.select(db.notes).get()).single;
    expect(row.topic, 'Baru');
    expect(row.noteDate, '2026-12-04');
    expect(row.categoryId, 'cat-2');
    expect(row.understanding, isNull);
    expect(row.isPinned, isTrue);
    expect(row.updatedAt, '2026-12-14T10:00:00.000Z');
    final List<OutboxEntry> pending = await outbox.pending();
    expect(pending, hasLength(3));
    expect(payloadOf(pending.last)['topic'], 'Baru');
    expect(payloadOf(pending.last)['is_pinned'], isTrue);
  });

  test('setTaskLink menghubungkan, memindahkan, dan melepas', () async {
    final String id = await repo.create(
      const NoteDraft(noteDate: '2026-12-03', topic: 'Topik'),
    );
    Future<String?> taskId() async =>
        (await db.select(db.notes).get()).single.taskId;

    await repo.setTaskLink(id, taskId: 'task-1', linked: true);
    expect(await taskId(), 'task-1');
    await repo.setTaskLink(id, taskId: 'task-2', linked: true);
    expect(await taskId(), 'task-2');
    // Melepas dari tugas yang sudah bukan pemiliknya tidak berpengaruh.
    await repo.setTaskLink(id, taskId: 'task-1', linked: false);
    expect(await taskId(), 'task-2');
    await repo.setTaskLink(id, taskId: 'task-2', linked: false);
    expect(await taskId(), isNull);
    expect(payloadOf((await outbox.pending()).last)['task_id'], isNull);
  });

  test('watchById tidak memuat catatan terhapus', () async {
    final String id = await repo.create(
      const NoteDraft(noteDate: '2026-12-03', topic: 'Topik'),
    );
    expect((await repo.watchById(id).first)?.topic, 'Topik');
    await repo.delete(id);
    expect(await repo.watchById(id).first, isNull);
  });
}
