import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/sync/attachment_uploader.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/attachments/data/attachment_file_store.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';

import '../../features/attachments/attachment_test_support.dart';

void main() {
  late AppDatabase db;
  late Outbox outbox;
  late Directory dir;
  late AttachmentFileStore files;
  late FakeAdapter adapter;
  late AttachmentUploader uploader;
  final DateTime now = DateTime.utc(2026, 12, 17, 9);

  setUp(() async {
    int counter = 0;
    db = AppDatabase(NativeDatabase.memory());
    outbox = Outbox(db, newId: () => 'm-${++counter}', clock: () => now);
    dir = await Directory.systemTemp.createTemp('relaxplan_up_');
    files = AttachmentFileStore(() async => dir);
    adapter = FakeAdapter((o) => jsonBody(uploadedJson('a1')));
    uploader = AttachmentUploader(
      api: fakeApi(adapter),
      db: db,
      outbox: outbox,
      files: files,
      clock: () => now,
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
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<void> queue(
    String id, {
    String state = AttachmentTransfer.queued,
    bool withFile = true,
    String ownerId = 't1',
    String createdAt = '2026-12-17T08:30:00.000Z',
  }) async {
    await db
        .into(db.attachments)
        .insert(
          AttachmentsCompanion.insert(
            id: id,
            ownerType: AttachmentOwner.task,
            ownerId: ownerId,
            originalName: 'laporan.pdf',
            mime: 'application/pdf',
            sizeBytes: 4,
            transferState: Value(state),
            createdAt: createdAt,
            updatedAt: createdAt,
          ),
        );
    if (withFile) {
      await files.writeBytes(id, <int>[1, 2, 3, 4]);
    }
  }

  Future<Attachment> rowOf(String id) =>
      (db.select(db.attachments)..where((a) => a.id.equals(id))).getSingle();

  test('mengunggah multipart dengan id, pemilik, dan berkas', () async {
    await queue('a1');
    final int done = await uploader.run();
    expect(done, 1);
    final RequestOptions request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/relaxplan/attachments');
    final FormData form = request.data as FormData;
    expect(Map<String, String>.fromEntries(form.fields), <String, String>{
      'id': 'a1',
      'owner_type': 'task',
      'owner_id': 't1',
    });
    expect(form.files.single.key, 'file');
    expect(form.files.single.value.filename, 'laporan.pdf');
    final Attachment row = await rowOf('a1');
    expect(row.transferState, AttachmentTransfer.synced);
    expect(row.updatedAt, '2026-12-17T09:00:01.000000Z');
    // Berkas lokal menjadi cache.
    expect(await files.exists('a1'), isTrue);
  });

  test('menunggu bila tugas pemilik masih punya mutasi di antrean', () async {
    await queue('a1');
    await outbox.enqueue(
      entity: SyncEntity.task,
      op: SyncOp.upsert,
      entityId: 't1',
    );
    expect(await uploader.run(), 0);
    expect(adapter.requests, isEmpty);
    expect((await rowOf('a1')).transferState, AttachmentTransfer.queued);
  });

  test('membuang antrean bila pemilik sudah dihapus di perangkat', () async {
    await queue('a1', ownerId: 'hilang');
    expect(await uploader.run(), 0);
    expect(adapter.requests, isEmpty);
    expect(await db.select(db.attachments).get(), isEmpty);
    expect(await files.exists('a1'), isFalse);
  });

  test(
    'berkas antrean hilang: ditandai gagal tanpa menyentuh jaringan',
    () async {
      await queue('a1', withFile: false);
      await uploader.run();
      final Attachment row = await rowOf('a1');
      expect(row.transferState, AttachmentTransfer.failed);
      expect(row.lastErrorCode, 'file_missing');
      expect(adapter.requests, isEmpty);
    },
  );

  test('penolakan pasti menandai gagal dengan kodenya dan lanjut', () async {
    await queue('a1', createdAt: '2026-12-17T08:30:00.000Z');
    await queue('a2', createdAt: '2026-12-17T08:31:00.000Z');
    adapter.handler = (o) {
      final FormData form = o.data as FormData;
      final String id = Map<String, String>.fromEntries(form.fields)['id']!;
      return id == 'a1'
          ? errorBody('quota_exceeded', 422)
          : jsonBody(uploadedJson('a2'));
    };
    expect(await uploader.run(), 1);
    final Attachment first = await rowOf('a1');
    expect(first.transferState, AttachmentTransfer.failed);
    expect(first.lastErrorCode, 'quota_exceeded');
    expect((await rowOf('a2')).transferState, AttachmentTransfer.synced);
  });

  test('413 dan 415 ditandai gagal menurut kodenya', () async {
    await queue('a1');
    adapter.handler = (_) => errorBody('file_too_large', 413);
    await uploader.run();
    expect((await rowOf('a1')).lastErrorCode, 'file_too_large');
    await (db.update(db.attachments)..where((a) => a.id.equals('a1'))).write(
      const AttachmentsCompanion(
        transferState: Value(AttachmentTransfer.queued),
      ),
    );
    adapter.handler = (_) => errorBody('unsupported_type', 415);
    await uploader.run();
    expect((await rowOf('a1')).lastErrorCode, 'unsupported_type');
  });

  test('owner_not_found tetap antre untuk putaran berikutnya', () async {
    await queue('a1');
    adapter.handler = (_) => errorBody('owner_not_found', 422);
    expect(await uploader.run(), 0);
    expect((await rowOf('a1')).transferState, AttachmentTransfer.queued);
  });

  test('offline dilempar ke SyncEngine dan baris tetap antre', () async {
    await queue('a1');
    adapter.handler = (o) => throw DioException.connectionError(
      requestOptions: o,
      reason: 'offline',
    );
    await expectLater(
      uploader.run(),
      throwsA(
        isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.offline),
      ),
    );
    expect((await rowOf('a1')).transferState, AttachmentTransfer.queued);
    expect(await files.exists('a1'), isTrue);
  });

  test('galat server menghentikan putaran tanpa melempar', () async {
    await queue('a1', createdAt: '2026-12-17T08:30:00.000Z');
    await queue('a2', createdAt: '2026-12-17T08:31:00.000Z');
    adapter.handler = (_) => errorBody('server_error', 500);
    expect(await uploader.run(), 0);
    expect(adapter.requests, hasLength(1));
    expect((await rowOf('a1')).transferState, AttachmentTransfer.queued);
    expect((await rowOf('a2')).transferState, AttachmentTransfer.queued);
  });

  test('hapus: DELETE ke server lalu baris dan berkas dibuang', () async {
    await queue('a1', state: AttachmentTransfer.deleting);
    adapter.handler = (_) => ResponseBody.fromString('', 204);
    expect(await uploader.run(), 1);
    expect(adapter.requests.single.method, 'DELETE');
    expect(adapter.requests.single.path, '/relaxplan/attachments/a1');
    expect(await db.select(db.attachments).get(), isEmpty);
    expect(await files.exists('a1'), isFalse);
  });

  test('hapus yang sudah tidak ada di server dianggap berhasil', () async {
    await queue('a1', state: AttachmentTransfer.deleting);
    adapter.handler = (_) => errorBody('not_found', 404);
    expect(await uploader.run(), 1);
    expect(await db.select(db.attachments).get(), isEmpty);
  });

  test('berkas tanpa baris dibersihkan setelah masa tenggang', () async {
    await files.writeBytes('yatim', <int>[1]);
    final File orphan = await files.fileFor('yatim');
    await orphan.setLastModified(
      DateTime.now().subtract(const Duration(hours: 1)),
    );
    await files.writeBytes('baru', <int>[1]);
    await uploader.run();
    expect(await files.exists('yatim'), isFalse);
    // Salinan yang baru ditulis dibiarkan (barisnya mungkin belum ada).
    expect(await files.exists('baru'), isTrue);
  });
}
