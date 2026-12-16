import 'dart:io';

import 'package:drift/drift.dart';
import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/attachments/data/attachment_file_store.dart';
import 'package:relaxplan/features/attachments/data/attachment_quota.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';

/// Lampiran berkas untuk tugas dan catatan (FR-P032, TASK-P100). Tulis lokal
/// lewat repository ini; unggah dan hapus ke server dijalankan
/// `AttachmentUploader` pada putaran sinkron (RULE-P022).
class AttachmentRepository {
  AttachmentRepository(
    this._db,
    this._api,
    this._files, {
    required this._clock,
    required this._newId,
    this.onWorkQueued,
  });

  static const String _collectionPath = '/relaxplan/attachments';

  final AppDatabase _db;
  final ApiClient _api;
  final AttachmentFileStore _files;
  final DateTime Function() _clock;
  final String Function() _newId;

  /// Dipanggil setelah ada unggahan atau hapus yang menunggu, untuk memicu
  /// sinkron (penundaan dan jeda ada di `SyncController`).
  final void Function()? onWorkQueued;

  /// Lampiran satu pemilik, terlama dulu. Yang sedang dihapus disembunyikan.
  Stream<List<Attachment>> watchForOwner(String ownerType, String ownerId) {
    return (_db.select(_db.attachments)
          ..where(
            (a) =>
                a.ownerType.equals(ownerType) &
                a.ownerId.equals(ownerId) &
                a.transferState.equals(AttachmentTransfer.deleting).not(),
          )
          ..orderBy(<OrderClauseGenerator<$AttachmentsTable>>[
            (a) => OrderingTerm.asc(a.createdAt),
            (a) => OrderingTerm.asc(a.id),
          ]))
        .watch();
  }

  /// Menambah berkas ke antrean unggah. [sourcePath] disalin ke penyimpanan
  /// privat, jadi berkas asli boleh dihapus pengguna setelahnya. Mengembalikan
  /// ID lampiran. Melempar [AttachmentRejectedException] bila ditolak.
  Future<String> addFile({
    required String ownerType,
    required String ownerId,
    required String sourcePath,
    required String displayName,
  }) async {
    if (!await _ownerAlive(ownerType, ownerId)) {
      throw const AttachmentRejectedException(AttachmentProblem.ownerMissing);
    }
    final String name = cleanAttachmentName(
      displayName,
      maxChars: AppConstants.attachmentNameMaxChars,
    );
    final String? mime = AttachmentTypes.mimeForName(name);
    if (mime == null) {
      throw const AttachmentRejectedException(
        AttachmentProblem.unsupportedType,
      );
    }
    final int size;
    try {
      size = await File(sourcePath).length();
    } on FileSystemException {
      throw const AttachmentRejectedException(AttachmentProblem.fileUnreadable);
    }
    if (size < 1) {
      throw const AttachmentRejectedException(AttachmentProblem.empty);
    }
    if (size > AppConstants.attachmentFileMaxBytes) {
      throw const AttachmentRejectedException(AttachmentProblem.tooLarge);
    }
    if (await _countForOwner(ownerType, ownerId) >=
        AppConstants.attachmentsPerItem) {
      throw const AttachmentRejectedException(AttachmentProblem.limitReached);
    }

    final String id = _newId();
    try {
      await _files.copyIn(id, sourcePath);
    } on FileSystemException {
      throw const AttachmentRejectedException(AttachmentProblem.fileUnreadable);
    }
    final String now = _clock().toUtc().toIso8601String();
    await _db
        .into(_db.attachments)
        .insert(
          AttachmentsCompanion.insert(
            id: id,
            ownerType: ownerType,
            ownerId: ownerId,
            originalName: name,
            mime: mime,
            sizeBytes: size,
            transferState: const Value(AttachmentTransfer.queued),
            createdAt: now,
            updatedAt: now,
          ),
        );
    onWorkQueued?.call();
    return id;
  }

  /// Menghapus lampiran. Yang belum pernah sampai ke server dibuang saat itu
  /// juga; yang sudah ada disembunyikan dan DELETE dikirim saat sinkron.
  Future<void> remove(String id) async {
    final Attachment? row = await _byId(id);
    if (row == null) {
      return;
    }
    if (row.transferState == AttachmentTransfer.synced) {
      await (_db.update(_db.attachments)..where((a) => a.id.equals(id))).write(
        AttachmentsCompanion(
          transferState: const Value(AttachmentTransfer.deleting),
          updatedAt: Value(_clock().toUtc().toIso8601String()),
        ),
      );
      onWorkQueued?.call();
      return;
    }
    if (row.transferState == AttachmentTransfer.deleting) {
      return;
    }
    await (_db.delete(_db.attachments)..where((a) => a.id.equals(id))).go();
    await _files.delete(id);
  }

  /// Mengulang unggahan yang ditolak (setelah pengguna membereskan sebabnya,
  /// mis. menghapus berkas lain). Tidak ada pengulangan otomatis
  /// (RULE-P044).
  Future<void> retry(String id) async {
    final Attachment? row = await _byId(id);
    if (row == null || row.transferState != AttachmentTransfer.failed) {
      return;
    }
    await (_db.update(_db.attachments)..where((a) => a.id.equals(id))).write(
      const AttachmentsCompanion(
        transferState: Value(AttachmentTransfer.queued),
        lastErrorCode: Value(null),
      ),
    );
    onWorkQueued?.call();
  }

  /// Berkas lampiran untuk dibuka. Memakai salinan lokal bila ada; bila
  /// tidak, mengunduh dari server (API-P005) lalu menyimpannya sebagai cache.
  /// Melempar `ApiException` bila unduhan gagal (offline, dll.) dan
  /// [AttachmentRejectedException] bila lampiran tidak ada atau berkas
  /// antrean hilang.
  Future<File> openFile(String id) async {
    final Attachment? row = await _byId(id);
    if (row == null || row.transferState == AttachmentTransfer.deleting) {
      throw const AttachmentRejectedException(AttachmentProblem.fileUnreadable);
    }
    final File local = await _files.fileFor(id);
    if (await local.exists()) {
      return local;
    }
    if (row.transferState != AttachmentTransfer.synced) {
      // Salinan antrean hilang dan server tidak punya: tidak bisa dibuka.
      throw const AttachmentRejectedException(AttachmentProblem.fileUnreadable);
    }
    final List<int> bytes = await _api.getBytes(
      '$_collectionPath/$id',
      timeout: AppConstants.attachmentTransferTimeout,
    );
    return _files.writeBytes(id, bytes);
  }

  /// Apakah berkas sudah ada di perangkat (dapat dibuka tanpa internet).
  Future<bool> isAvailableOffline(String id) => _files.exists(id);

  /// Kuota dari server (API-P011). Melempar `ApiException` bila gagal;
  /// pemanggil memakai [AttachmentQuota.fallback] bila perlu.
  Future<AttachmentQuota> fetchQuota() async {
    final JsonMap data = await _api.get('$_collectionPath/quota');
    return AttachmentQuota.fromJson(data['quota']) ??
        const AttachmentQuota.fallback();
  }

  Future<Attachment?> _byId(String id) => (_db.select(
    _db.attachments,
  )..where((a) => a.id.equals(id))).getSingleOrNull();

  /// Berkas yang dihitung terhadap batas per pemilik: yang ada di server atau
  /// menunggu diunggah (yang gagal atau sedang dihapus tidak).
  Future<int> _countForOwner(String ownerType, String ownerId) async {
    final List<Attachment> rows =
        await (_db.select(_db.attachments)..where(
              (a) =>
                  a.ownerType.equals(ownerType) &
                  a.ownerId.equals(ownerId) &
                  a.transferState.isIn(<String>[
                    AttachmentTransfer.synced,
                    AttachmentTransfer.queued,
                  ]),
            ))
            .get();
    return rows.length;
  }

  Future<bool> _ownerAlive(String ownerType, String ownerId) =>
      ownerExists(_db, ownerType, ownerId);
}

/// Tugas atau catatan hidup dengan [ownerId] ada di basis data lokal.
Future<bool> ownerExists(
  AppDatabase db,
  String ownerType,
  String ownerId,
) async {
  if (ownerType == AttachmentOwner.note) {
    final Note? note = await (db.select(
      db.notes,
    )..where((n) => n.id.equals(ownerId))).getSingleOrNull();
    return note != null && !note.isDeleted;
  }
  if (ownerType == AttachmentOwner.task) {
    final Task? task = await (db.select(
      db.tasks,
    )..where((t) => t.id.equals(ownerId))).getSingleOrNull();
    return task != null && !task.isDeleted;
  }
  return false;
}

/// Membuang tautan dan lampiran lokal milik tugas atau catatan yang dihapus.
/// Dipanggil di dalam transaksi hapus pemilik. Server menaruh tombstone pada
/// keduanya saat mutasi hapus pemilik diterima, jadi tidak ada mutasi
/// tambahan. Berkas lokalnya dibersihkan `AttachmentUploader` setelah sinkron.
Future<void> dropOwnerAttachments(
  AppDatabase db,
  String ownerType,
  String ownerId,
) async {
  await (db.delete(db.attachmentLinks)..where(
        (l) => l.ownerType.equals(ownerType) & l.ownerId.equals(ownerId),
      ))
      .go();
  await (db.delete(db.attachments)..where(
        (a) => a.ownerType.equals(ownerType) & a.ownerId.equals(ownerId),
      ))
      .go();
}
