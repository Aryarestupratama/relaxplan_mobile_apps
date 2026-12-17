import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/pull_applier.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';

JsonMap _attachment(
  String id,
  String updatedAt, {
  bool deleted = false,
  String name = 'laporan.pdf',
}) => <String, Object?>{
  'entity': 'attachment',
  'id': id,
  'deleted': deleted,
  'updated_at': updatedAt,
  'data': deleted
      ? <String, Object?>{}
      : <String, Object?>{
          'owner_type': 'task',
          'owner_id': 't1',
          'original_name': name,
          'mime': 'application/pdf',
          'size_bytes': 1234,
        },
};

JsonMap _link(String id, String updatedAt, {bool deleted = false}) =>
    <String, Object?>{
      'entity': 'link',
      'id': id,
      'deleted': deleted,
      'updated_at': updatedAt,
      'data': deleted
          ? <String, Object?>{}
          : <String, Object?>{
              'owner_type': 'note',
              'owner_id': 'n1',
              'url': 'https://drive.example.com/a',
              'description': 'Data praktikum',
            },
    };

void main() {
  late AppDatabase db;
  late PullApplier applier;
  const Set<String> none = <String>{};

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    applier = PullApplier(db);
  });
  tearDown(() => db.close());

  Future<PullApplyResult> apply(
    List<JsonMap> changes, {
    Set<String> pending = none,
  }) => applier.apply(changes, pendingKeys: pending, forceKeys: none);

  test('attachment dari server disisipkan sebagai tersinkron', () async {
    final PullApplyResult r = await apply(<JsonMap>[
      _attachment('a1', '2026-12-17T09:00:00.000000Z'),
    ]);
    expect(r.applied, 1);
    final Attachment row = await db.select(db.attachments).getSingle();
    expect(row.originalName, 'laporan.pdf');
    expect(row.sizeBytes, 1234);
    expect(row.ownerType, 'task');
    expect(row.transferState, AttachmentTransfer.synced);
    expect(row.createdAt, '2026-12-17T09:00:00.000000Z');
  });

  test(
    'attachment antrean unggah dilengkapi pull tanpa kehilangan keadaan lain',
    () async {
      await db
          .into(db.attachments)
          .insert(
            AttachmentsCompanion.insert(
              id: 'a1',
              ownerType: 'task',
              ownerId: 't1',
              originalName: 'laporan.pdf',
              mime: 'application/pdf',
              sizeBytes: 1,
              transferState: const Value(AttachmentTransfer.queued),
              createdAt: '2026-12-17T08:00:00.000000Z',
              updatedAt: '2026-12-17T08:00:00.000000Z',
            ),
          );
      await apply(<JsonMap>[_attachment('a1', '2026-12-17T09:00:00.000000Z')]);
      final Attachment row = await db.select(db.attachments).getSingle();
      expect(row.transferState, AttachmentTransfer.synced);
      expect(row.sizeBytes, 1234);
      expect(row.createdAt, '2026-12-17T08:00:00.000000Z');
    },
  );

  test(
    'attachment yang sedang dihapus di perangkat tidak dihidupkan pull',
    () async {
      await db
          .into(db.attachments)
          .insert(
            AttachmentsCompanion.insert(
              id: 'a1',
              ownerType: 'task',
              ownerId: 't1',
              originalName: 'laporan.pdf',
              mime: 'application/pdf',
              sizeBytes: 1,
              transferState: const Value(AttachmentTransfer.deleting),
              createdAt: '2026-12-17T08:00:00.000000Z',
              updatedAt: '2026-12-17T08:00:00.000000Z',
            ),
          );
      final PullApplyResult r = await apply(<JsonMap>[
        _attachment('a1', '2026-12-17T09:00:00.000000Z'),
      ]);
      expect(r.applied, 0);
      expect(
        (await db.select(db.attachments).getSingle()).transferState,
        AttachmentTransfer.deleting,
      );
    },
  );

  test('tombstone attachment dan link membuang barisnya', () async {
    await apply(<JsonMap>[
      _attachment('a1', '2026-12-17T09:00:00.000000Z'),
      _link('l1', '2026-12-17T09:00:00.000000Z'),
    ]);
    expect(await db.select(db.attachments).get(), hasLength(1));
    expect(await db.select(db.attachmentLinks).get(), hasLength(1));
    await apply(<JsonMap>[
      _attachment('a1', '2026-12-17T10:00:00.000000Z', deleted: true),
      _link('l1', '2026-12-17T10:00:00.000000Z', deleted: true),
    ]);
    expect(await db.select(db.attachments).get(), isEmpty);
    expect(await db.select(db.attachmentLinks).get(), isEmpty);
  });

  test(
    'link dari server disisipkan, lalu ditimpa bila server tidak lebih lama',
    () async {
      await apply(<JsonMap>[_link('l1', '2026-12-17T09:00:00.000000Z')]);
      final AttachmentLink row = await db
          .select(db.attachmentLinks)
          .getSingle();
      expect(row.url, 'https://drive.example.com/a');
      expect(row.ownerType, 'note');
      expect(row.isDeleted, isFalse);
      // Pull berulang idempoten.
      final PullApplyResult again = await apply(<JsonMap>[
        _link('l1', '2026-12-17T08:00:00.000000Z'),
      ]);
      expect(again.applied, 0);
    },
  );

  test('link dengan mutasi menunggu tidak ditimpa', () async {
    final PullApplyResult r = await apply(
      <JsonMap>[_link('l1', '2026-12-17T09:00:00.000000Z')],
      pending: <String>{'link:l1'},
    );
    expect(r.skipped, 1);
    expect(await db.select(db.attachmentLinks).get(), isEmpty);
  });

  test('data attachment atau link yang rusak dihitung invalid', () async {
    final PullApplyResult r = await apply(<JsonMap>[
      <String, Object?>{
        'entity': 'attachment',
        'id': 'x',
        'deleted': false,
        'updated_at': '2026-12-17T09:00:00.000000Z',
        'data': <String, Object?>{'owner_type': 'task'},
      },
      <String, Object?>{
        'entity': 'link',
        'id': 'y',
        'deleted': false,
        'updated_at': '2026-12-17T09:00:00.000000Z',
        'data': <String, Object?>{'url': 'https://a.example.com'},
      },
    ]);
    expect(r.invalid, 2);
  });
}
