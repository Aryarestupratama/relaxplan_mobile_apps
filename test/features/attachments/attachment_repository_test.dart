import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/features/attachments/data/attachment_file_store.dart';
import 'package:relaxplan/features/attachments/data/attachment_quota.dart';
import 'package:relaxplan/features/attachments/data/attachment_repository.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';

import 'attachment_test_support.dart';

void main() {
  late AppDatabase db;
  late Directory dir;
  late Directory sourceDir;
  late AttachmentFileStore files;
  late FakeAdapter adapter;
  late AttachmentRepository repo;
  late int queuedSignals;
  final DateTime now = DateTime.utc(2026, 12, 17, 9);

  setUp(() async {
    int counter = 0;
    queuedSignals = 0;
    db = AppDatabase(NativeDatabase.memory());
    dir = await Directory.systemTemp.createTemp('relaxplan_att_');
    sourceDir = await Directory.systemTemp.createTemp('relaxplan_src_');
    files = AttachmentFileStore(() async => dir);
    adapter = FakeAdapter((_) => errorBody('server_error', 500));
    repo = AttachmentRepository(
      db,
      fakeApi(adapter),
      files,
      clock: () => now,
      newId: () => 'a-${++counter}',
      onWorkQueued: () => queuedSignals++,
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
    await sourceDir.delete(recursive: true);
  });

  Future<String> source(String name, {int bytes = 4}) async {
    final File file = File('${sourceDir.path}/$name');
    await file.writeAsBytes(List<int>.filled(bytes, 1));
    return file.path;
  }

  Future<AttachmentProblem?> problemOf(Future<Object?> Function() run) async {
    try {
      await run();
    } on AttachmentRejectedException catch (error) {
      return error.problem;
    }
    return null;
  }

  Future<String> add(String name, {int bytes = 4}) async => repo.addFile(
    ownerType: AttachmentOwner.task,
    ownerId: 't1',
    sourcePath: await source(name, bytes: bytes),
    displayName: name,
  );

  test(
    'addFile menyalin berkas, mengantre unggahan, dan memicu sinkron',
    () async {
      final String id = await add('data.xlsx');
      final Attachment row = (await db.select(db.attachments).get()).single;
      expect(row.id, id);
      expect(row.originalName, 'data.xlsx');
      expect(row.sizeBytes, 4);
      expect(row.transferState, AttachmentTransfer.queued);
      expect(row.mime, contains('spreadsheetml'));
      expect(await files.exists(id), isTrue);
      expect(queuedSignals, 1);
      // Antrean mutasi tidak dipakai berkas.
      expect(await db.select(db.outboxEntries).get(), isEmpty);
    },
  );

  test(
    'menolak tipe, ukuran, berkas kosong, dan pemilik yang tidak ada',
    () async {
      expect(
        await problemOf(() => add('video.mp4')),
        AttachmentProblem.unsupportedType,
      );
      expect(
        await problemOf(() => add('kosong.pdf', bytes: 0)),
        AttachmentProblem.empty,
      );
      expect(
        await problemOf(() => add('besar.pdf', bytes: 5 * 1024 * 1024 + 1)),
        AttachmentProblem.tooLarge,
      );
      expect(
        await problemOf(
          () async => repo.addFile(
            ownerType: AttachmentOwner.task,
            ownerId: 'tidak-ada',
            sourcePath: await source('a.pdf'),
            displayName: 'a.pdf',
          ),
        ),
        AttachmentProblem.ownerMissing,
      );
      expect(
        await problemOf(
          () => repo.addFile(
            ownerType: AttachmentOwner.task,
            ownerId: 't1',
            sourcePath: '${sourceDir.path}/tidak-ada.pdf',
            displayName: 'tidak-ada.pdf',
          ),
        ),
        AttachmentProblem.fileUnreadable,
      );
      expect(await db.select(db.attachments).get(), isEmpty);
    },
  );

  test('maksimal 3 berkas per pemilik; yang gagal tidak dihitung', () async {
    await add('a.pdf');
    await add('b.pdf');
    final String third = await add('c.pdf');
    expect(await problemOf(() => add('d.pdf')), AttachmentProblem.limitReached);
    await (db.update(db.attachments)..where((a) => a.id.equals(third))).write(
      const AttachmentsCompanion(
        transferState: Value(AttachmentTransfer.failed),
      ),
    );
    expect(await problemOf(() => add('d.pdf')), isNull);
  });

  test('remove membuang lampiran antrean saat itu juga', () async {
    final String id = await add('a.pdf');
    await repo.remove(id);
    expect(await db.select(db.attachments).get(), isEmpty);
    expect(await files.exists(id), isFalse);
  });

  test(
    'remove lampiran di server menyembunyikannya dan menunggu DELETE',
    () async {
      final String id = await add('a.pdf');
      await (db.update(db.attachments)..where((a) => a.id.equals(id))).write(
        const AttachmentsCompanion(
          transferState: Value(AttachmentTransfer.synced),
        ),
      );
      queuedSignals = 0;
      await repo.remove(id);
      final Attachment row = (await db.select(db.attachments).get()).single;
      expect(row.transferState, AttachmentTransfer.deleting);
      expect(queuedSignals, 1);
      expect(
        await repo.watchForOwner(AttachmentOwner.task, 't1').first,
        isEmpty,
      );
    },
  );

  test('retry mengantre ulang lampiran yang ditolak', () async {
    final String id = await add('a.pdf');
    await (db.update(db.attachments)..where((a) => a.id.equals(id))).write(
      const AttachmentsCompanion(
        transferState: Value(AttachmentTransfer.failed),
        lastErrorCode: Value('quota_exceeded'),
      ),
    );
    await repo.retry(id);
    final Attachment row = (await db.select(db.attachments).get()).single;
    expect(row.transferState, AttachmentTransfer.queued);
    expect(row.lastErrorCode, isNull);
  });

  test('openFile memakai salinan lokal tanpa jaringan', () async {
    final String id = await add('a.pdf');
    final File file = await repo.openFile(id);
    expect(await file.length(), 4);
    expect(adapter.requests, isEmpty);
  });

  test('openFile mengunduh sekali lalu memakai cache', () async {
    await db
        .into(db.attachments)
        .insert(
          AttachmentsCompanion.insert(
            id: 'srv-1',
            ownerType: AttachmentOwner.task,
            ownerId: 't1',
            originalName: 'dari-server.pdf',
            mime: 'application/pdf',
            sizeBytes: 3,
            createdAt: '2026-12-17T08:00:00.000Z',
            updatedAt: '2026-12-17T08:00:00.000Z',
          ),
        );
    adapter.handler = (_) => bytesBody(<int>[7, 8, 9]);
    final File first = await repo.openFile('srv-1');
    expect(await first.readAsBytes(), <int>[7, 8, 9]);
    expect(adapter.requests.single.path, '/relaxplan/attachments/srv-1');
    adapter.handler = (_) => errorBody('server_error', 500);
    final File second = await repo.openFile('srv-1');
    expect(second.path, first.path);
    expect(adapter.requests, hasLength(1));
  });

  test(
    'openFile offline melempar galat offline dan tidak menulis berkas',
    () async {
      await db
          .into(db.attachments)
          .insert(
            AttachmentsCompanion.insert(
              id: 'srv-2',
              ownerType: AttachmentOwner.task,
              ownerId: 't1',
              originalName: 'x.pdf',
              mime: 'application/pdf',
              sizeBytes: 3,
              createdAt: '2026-12-17T08:00:00.000Z',
              updatedAt: '2026-12-17T08:00:00.000Z',
            ),
          );
      adapter.handler = (options) => throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
      await expectLater(
        repo.openFile('srv-2'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.kind,
            'kind',
            ApiErrorKind.offline,
          ),
        ),
      );
      expect(await files.exists('srv-2'), isFalse);
    },
  );

  test(
    'fetchQuota membaca API-P011 dan cadangan bila bentuknya salah',
    () async {
      adapter.handler = (_) => jsonBody(<String, Object?>{
        'data': <String, Object?>{
          'quota': <String, Object?>{
            'used_bytes': 1000,
            'limit_bytes': 52428800,
            'remaining_bytes': 52427800,
            'file_max_bytes': 5242880,
            'per_item_max': 3,
            'links_per_item_max': 10,
          },
        },
      });
      final AttachmentQuota quota = await repo.fetchQuota();
      expect(quota.usedBytes, 1000);
      expect(quota.remainingBytes, 52427800);
      expect(quota.perItemMax, 3);
      adapter.handler = (_) => jsonBody(<String, Object?>{
        'data': <String, Object?>{'quota': 'rusak'},
      });
      expect((await repo.fetchQuota()).limitBytes, 50 * 1024 * 1024);
    },
  );

  test(
    'dropOwnerAttachments membuang tautan dan lampiran pemilik saja',
    () async {
      await add('a.pdf');
      await db
          .into(db.attachmentLinks)
          .insert(
            AttachmentLinksCompanion.insert(
              id: 'l1',
              ownerType: AttachmentOwner.task,
              ownerId: 't1',
              url: 'https://a.example.com',
              description: 'x',
              createdAt: '2026-12-17T08:00:00.000Z',
              updatedAt: '2026-12-17T08:00:00.000Z',
            ),
          );
      await db
          .into(db.attachmentLinks)
          .insert(
            AttachmentLinksCompanion.insert(
              id: 'l2',
              ownerType: AttachmentOwner.note,
              ownerId: 't1',
              url: 'https://b.example.com',
              description: 'catatan dengan ID sama',
              createdAt: '2026-12-17T08:00:00.000Z',
              updatedAt: '2026-12-17T08:00:00.000Z',
            ),
          );
      await dropOwnerAttachments(db, AttachmentOwner.task, 't1');
      expect(await db.select(db.attachments).get(), isEmpty);
      expect((await db.select(db.attachmentLinks).get()).single.id, 'l2');
    },
  );

  test('cleanAttachmentName dan AttachmentTypes', () {
    expect(
      cleanAttachmentName('/a/b/Laporan Akhir.PDF', maxChars: 200),
      'Laporan Akhir.PDF',
    );
    expect(cleanAttachmentName('..', maxChars: 200), 'berkas');
    expect(cleanAttachmentName('x' * 300, maxChars: 200), hasLength(200));
    expect(AttachmentTypes.mimeForName('Foto.JPG'), 'image/jpeg');
    expect(AttachmentTypes.mimeForName('catatan.txt'), isNull);
    expect(AttachmentTypes.mimeForName('tanpa-ekstensi'), isNull);
  });
}
