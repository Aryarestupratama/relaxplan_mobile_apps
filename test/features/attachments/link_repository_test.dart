import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/attachments/data/link_repository.dart';

void main() {
  late AppDatabase db;
  late Outbox outbox;
  late LinkRepository repo;
  final DateTime now = DateTime.utc(2026, 12, 17, 9);

  setUp(() async {
    int counter = 0;
    db = AppDatabase(NativeDatabase.memory());
    outbox = Outbox(db, newId: () => 'm-${++counter}', clock: () => now);
    repo = LinkRepository(
      db,
      outbox,
      clock: () => now,
      newId: () => 'l-${++counter}',
    );
    await db
        .into(db.tasks)
        .insert(
          TasksCompanion.insert(
            id: 't1',
            title: 'Laporan',
            createdAt: '2026-12-17T08:00:00.000Z',
            updatedAt: '2026-12-17T08:00:00.000Z',
          ),
        );
  });
  tearDown(() => db.close());

  Future<AttachmentProblem?> problemOf(Future<Object?> Function() run) async {
    try {
      await run();
    } on AttachmentRejectedException catch (error) {
      return error.problem;
    }
    return null;
  }

  test('add menulis baris lokal dan antrean sekaligus', () async {
    final String id = await repo.add(
      ownerType: AttachmentOwner.task,
      ownerId: 't1',
      url: '  https://drive.example.com/berkas  ',
      description: '  Data praktikum ',
    );
    final AttachmentLink row = (await db.select(db.attachmentLinks).get())
        .single;
    expect(row.id, id);
    expect(row.url, 'https://drive.example.com/berkas');
    expect(row.description, 'Data praktikum');
    final OutboxEntry entry = (await db.select(db.outboxEntries).get()).single;
    expect(entry.entity, 'link');
    expect(entry.op, 'upsert');
    final Map<String, Object?> payload =
        jsonDecode(entry.payloadJson) as Map<String, Object?>;
    expect(payload['owner_type'], 'task');
    expect(payload['owner_id'], 't1');
    expect(payload['url'], 'https://drive.example.com/berkas');
    expect(payload['description'], 'Data praktikum');
  });

  test('menolak tautan yang bukan http atau https', () async {
    for (final String url in <String>[
      'ftp://example.com/a',
      'javascript:alert(1)',
      'example.com',
      '',
      'https://',
    ]) {
      expect(
        await problemOf(
          () => repo.add(
            ownerType: AttachmentOwner.task,
            ownerId: 't1',
            url: url,
            description: 'x',
          ),
        ),
        AttachmentProblem.invalidUrl,
        reason: url,
      );
    }
    expect(await db.select(db.attachmentLinks).get(), isEmpty);
    expect(await db.select(db.outboxEntries).get(), isEmpty);
  });

  test('deskripsi wajib dan maksimal 200 karakter', () async {
    expect(
      await problemOf(
        () => repo.add(
          ownerType: AttachmentOwner.task,
          ownerId: 't1',
          url: 'https://a.example.com',
          description: '   ',
        ),
      ),
      AttachmentProblem.descriptionMissing,
    );
    expect(
      await problemOf(
        () => repo.add(
          ownerType: AttachmentOwner.task,
          ownerId: 't1',
          url: 'https://a.example.com',
          description: 'x' * 201,
        ),
      ),
      AttachmentProblem.descriptionTooLong,
    );
  });

  test('pemilik harus ada, dan maksimal 10 tautan per pemilik', () async {
    expect(
      await problemOf(
        () => repo.add(
          ownerType: AttachmentOwner.task,
          ownerId: 'tidak-ada',
          url: 'https://a.example.com',
          description: 'x',
        ),
      ),
      AttachmentProblem.ownerMissing,
    );
    for (int i = 0; i < 10; i++) {
      await repo.add(
        ownerType: AttachmentOwner.task,
        ownerId: 't1',
        url: 'https://a.example.com/$i',
        description: 'Tautan $i',
      );
    }
    expect(
      await problemOf(
        () => repo.add(
          ownerType: AttachmentOwner.task,
          ownerId: 't1',
          url: 'https://a.example.com/11',
          description: 'Kesebelas',
        ),
      ),
      AttachmentProblem.limitReached,
    );
  });

  test('delete menandai hapus dan mengantrekan mutasi hapus', () async {
    final String id = await repo.add(
      ownerType: AttachmentOwner.task,
      ownerId: 't1',
      url: 'https://a.example.com',
      description: 'x',
    );
    await repo.delete(id);
    final AttachmentLink row = (await db.select(db.attachmentLinks).get())
        .single;
    expect(row.isDeleted, isTrue);
    final List<OutboxEntry> queue = await outbox.pending();
    expect(queue.map((e) => e.op), <String>['upsert', 'delete']);
    expect(
      await repo.watchForOwner(AttachmentOwner.task, 't1').first,
      isEmpty,
    );
    // Hapus ulang tidak menambah antrean.
    await repo.delete(id);
    expect(await outbox.pending(), hasLength(2));
  });
}
