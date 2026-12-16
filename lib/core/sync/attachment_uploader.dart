import 'dart:io';

import 'package:drift/drift.dart';
import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/attachments/data/attachment_file_store.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';

/// Jalur kirim lampiran berkas, dijalankan `SyncEngine` setelah mutasi
/// terkirim dan sebelum tarik (TASK-P100). Berkas tidak lewat `outbox`
/// (API-P002 menolak mutasi `attachment`); antreannya adalah baris
/// `attachments` berstatus `queued` (unggah) dan `deleting` (hapus).
///
/// Aturan:
/// - lampiran baru baru diunggah setelah tugas atau catatan pemiliknya tidak
///   punya mutasi menunggu (server menolak pemilik yang belum ada);
/// - tidak ada pengulangan otomatis (RULE-P044): satu putaran = satu
///   percobaan;
/// - galat jaringan, batas laju, dan sesi dilempar ke `SyncEngine` agar
///   laporan sinkron benar; galat server lain menghentikan putaran ini saja;
/// - penolakan yang pasti (terlalu besar, tipe, batas, kuota) menandai baris
///   `failed` dengan kodenya; pengguna yang memutuskan (TASK-P101);
/// - nama berkas, isi, dan tautan tidak pernah masuk log (RULE-P040).
class AttachmentUploader {
  AttachmentUploader({
    required this._api,
    required this._db,
    required this._outbox,
    required this._files,
    required this._clock,
  });

  static const String _collectionPath = '/relaxplan/attachments';

  /// Kode galat server yang tidak akan berhasil bila diulang tanpa perubahan.
  static const Set<String> _permanentCodes = <String>{
    'file_too_large',
    'unsupported_type',
    'attachments_limit',
    'quota_exceeded',
    'conflict',
    'validation_failed',
  };

  final ApiClient _api;
  final AppDatabase _db;
  final Outbox _outbox;
  final AttachmentFileStore _files;
  final DateTime Function() _clock;

  /// Menjalankan antrean sekali. Mengembalikan jumlah lampiran yang selesai
  /// diunggah atau dihapus di server.
  Future<int> run() async {
    int done = 0;
    try {
      final List<Attachment> queue =
          await (_db.select(_db.attachments)
                ..where(
                  (a) => a.transferState.isIn(<String>[
                    AttachmentTransfer.queued,
                    AttachmentTransfer.deleting,
                  ]),
                )
                ..orderBy(<OrderClauseGenerator<$AttachmentsTable>>[
                  (a) => OrderingTerm.asc(a.createdAt),
                ]))
              .get();
      final Set<String> pending = await _outbox.pendingKeys();
      for (final Attachment row in queue) {
        final bool? finished = row.transferState == AttachmentTransfer.deleting
            ? await _delete(row)
            : await _upload(row, pending);
        if (finished == null) {
          break;
        }
        if (finished) {
          done++;
        }
      }
    } finally {
      await _sweepFiles();
    }
    return done;
  }

  /// `true`: selesai. `false`: dilewati atau ditandai gagal, lanjut ke
  /// berikutnya. `null`: hentikan putaran ini.
  Future<bool?> _delete(Attachment row) async {
    try {
      await _api.delete('$_collectionPath/${row.id}');
    } on ApiException catch (error) {
      if (error.kind != ApiErrorKind.notFound) {
        return _onError(error, row, deleting: true);
      }
      // Sudah tidak ada di server: sama dengan berhasil (DELETE idempoten).
    }
    await (_db.delete(_db.attachments)..where((a) => a.id.equals(row.id))).go();
    await _files.delete(row.id);
    return true;
  }

  Future<bool?> _upload(Attachment row, Set<String> pendingKeys) async {
    if (!await _ownerAlive(row)) {
      // Tugas atau catatannya sudah dihapus di perangkat ini: salinan
      // berkasnya tidak berguna lagi.
      await (_db.delete(
        _db.attachments,
      )..where((a) => a.id.equals(row.id))).go();
      await _files.delete(row.id);
      return false;
    }
    if (pendingKeys.contains(Outbox.keyOf(row.ownerType, row.ownerId))) {
      return false;
    }
    final File? source = await _sourceFile(row.id);
    if (source == null) {
      await _markFailed(row.id, 'file_missing');
      return false;
    }
    final JsonMap data;
    try {
      data = await _api.upload(
        _collectionPath,
        fields: <String, String>{
          'id': row.id,
          'owner_type': row.ownerType,
          'owner_id': row.ownerId,
        },
        fileField: 'file',
        filePath: source.path,
        fileName: row.originalName,
        timeout: AppConstants.attachmentTransferTimeout,
      );
    } on ApiException catch (error) {
      return _onError(error, row, deleting: false);
    } on FileSystemException {
      await _markFailed(row.id, 'file_missing');
      return false;
    }
    await _applyUploaded(row.id, data['attachment']);
    return true;
  }

  Future<File?> _sourceFile(String id) async {
    final File file = await _files.fileFor(id);
    return await file.exists() ? file : null;
  }

  Future<bool> _ownerAlive(Attachment row) async {
    if (row.ownerType == AttachmentOwner.note) {
      final Note? note = await (_db.select(
        _db.notes,
      )..where((n) => n.id.equals(row.ownerId))).getSingleOrNull();
      return note != null && !note.isDeleted;
    }
    final Task? task = await (_db.select(
      _db.tasks,
    )..where((t) => t.id.equals(row.ownerId))).getSingleOrNull();
    return task != null && !task.isDeleted;
  }

  /// Menyalin metadata jawaban server ke baris lokal; berkas lokal menjadi
  /// cache. Bila bentuk jawaban tidak dikenal, baris tetap ditandai selesai
  /// (server sudah menerima) dan pull berikutnya melengkapi metadatanya.
  Future<void> _applyUploaded(String id, Object? raw) async {
    String? name;
    String? mime;
    int? size;
    String? updatedAt;
    if (raw is Map<String, Object?>) {
      final Object? n = raw['original_name'];
      final Object? m = raw['mime'];
      final Object? s = raw['size_bytes'];
      final Object? u = raw['updated_at'];
      name = n is String && n.isNotEmpty ? n : null;
      mime = m is String && m.isNotEmpty ? m : null;
      size = s is int ? s : null;
      updatedAt = u is String && u.isNotEmpty ? u : null;
    }
    await (_db.update(_db.attachments)..where((a) => a.id.equals(id))).write(
      AttachmentsCompanion(
        originalName: Value.absentIfNull(name),
        mime: Value.absentIfNull(mime),
        sizeBytes: Value.absentIfNull(size),
        transferState: const Value(AttachmentTransfer.synced),
        lastErrorCode: const Value(null),
        updatedAt: Value(updatedAt ?? _clock().toUtc().toIso8601String()),
      ),
    );
  }

  Future<void> _markFailed(String id, String code) async {
    await (_db.update(_db.attachments)..where((a) => a.id.equals(id))).write(
      AttachmentsCompanion(
        transferState: const Value(AttachmentTransfer.failed),
        lastErrorCode: Value(code),
      ),
    );
  }

  Future<bool?> _onError(
    ApiException error,
    Attachment row, {
    required bool deleting,
  }) async {
    final String? code = error.code;
    if (!deleting && code != null) {
      if (_permanentCodes.contains(code)) {
        await _markFailed(row.id, code);
        return false;
      }
      if (code == 'owner_not_found') {
        // Pemilik belum sampai ke server; coba lagi pada putaran berikutnya.
        return false;
      }
    }
    switch (error.kind) {
      case ApiErrorKind.offline:
      case ApiErrorKind.timeout:
      case ApiErrorKind.rateLimited:
      case ApiErrorKind.unauthenticated:
      case ApiErrorKind.accountInactive:
      case ApiErrorKind.unverified:
      case ApiErrorKind.forbidden:
      case ApiErrorKind.consentRequired:
        throw error;
      case ApiErrorKind.payloadTooLarge:
        if (!deleting) {
          await _markFailed(row.id, code ?? 'file_too_large');
          return false;
        }
        return null;
      case ApiErrorKind.notFound:
      case ApiErrorKind.validation:
      case ApiErrorKind.cursorExpired:
      case ApiErrorKind.serviceUnavailable:
      case ApiErrorKind.server:
      case ApiErrorKind.invalidResponse:
      case ApiErrorKind.unknown:
        return null;
    }
  }

  /// Membuang berkas yang tidak punya baris lampiran (lampiran dihapus lewat
  /// pull atau pemiliknya dihapus).
  Future<void> _sweepFiles() async {
    try {
      final List<Attachment> rows = await _db.select(_db.attachments).get();
      await _files.deleteExcept(<String>{
        for (final Attachment row in rows) row.id,
      }, minAge: AppConstants.attachmentOrphanGrace);
    } on Exception {
      // Pembersihan gagal tidak boleh menggagalkan sinkron.
    }
  }
}
