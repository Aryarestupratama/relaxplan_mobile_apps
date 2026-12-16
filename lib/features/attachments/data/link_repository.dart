import 'package:drift/drift.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/sync/outbox.dart';
import 'package:relaxplan/features/attachments/data/attachment_repository.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';

/// Pemeriksaan tautan lampiran (Schema ENT-P11): hanya http atau https,
/// deskripsi wajib. Murni; dipakai repository dan formulir (TASK-P101).
abstract final class LinkValidator {
  /// `null` bila sah. [url] dan [description] dipotong spasi lebih dulu oleh
  /// pemanggil lewat [normalizeUrl] dan `trim()`.
  static AttachmentProblem? check(String url, String description) {
    final Uri? uri = Uri.tryParse(url);
    final bool urlOk =
        url.isNotEmpty &&
        url.length <= AppConstants.linkUrlMaxChars &&
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    if (!urlOk) {
      return AttachmentProblem.invalidUrl;
    }
    if (description.isEmpty) {
      return AttachmentProblem.descriptionMissing;
    }
    if (description.length > AppConstants.linkDescriptionMaxChars) {
      return AttachmentProblem.descriptionTooLong;
    }
    return null;
  }

  static String normalizeUrl(String raw) => raw.trim();
}

/// Tautan lampiran untuk tugas dan catatan, dipakai bila kuota berkas penuh
/// (OQ-P81). Entitas sinkron penuh `link`: tulis lokal dan antrean dalam satu
/// transaksi (RULE-P034).
class LinkRepository {
  LinkRepository(
    this._db,
    this._outbox, {
    required this._clock,
    required this._newId,
  });

  final AppDatabase _db;
  final Outbox _outbox;
  final DateTime Function() _clock;
  final String Function() _newId;

  /// Tautan satu pemilik, terlama dulu.
  Stream<List<AttachmentLink>> watchForOwner(
    String ownerType,
    String ownerId,
  ) {
    return (_db.select(_db.attachmentLinks)
          ..where(
            (l) =>
                l.ownerType.equals(ownerType) &
                l.ownerId.equals(ownerId) &
                l.isDeleted.equals(false),
          )
          ..orderBy(<OrderClauseGenerator<$AttachmentLinksTable>>[
            (l) => OrderingTerm.asc(l.createdAt),
            (l) => OrderingTerm.asc(l.id),
          ]))
        .watch();
  }

  /// Menyimpan tautan. Melempar [AttachmentRejectedException] bila tidak sah,
  /// pemilik tidak ada, atau sudah 10 tautan pada pemilik ini.
  Future<String> add({
    required String ownerType,
    required String ownerId,
    required String url,
    required String description,
  }) {
    final String cleanUrl = LinkValidator.normalizeUrl(url);
    final String cleanDescription = description.trim();
    final AttachmentProblem? problem = LinkValidator.check(
      cleanUrl,
      cleanDescription,
    );
    if (problem != null) {
      throw AttachmentRejectedException(problem);
    }
    return _db.transaction(() async {
      if (!await ownerExists(_db, ownerType, ownerId)) {
        throw const AttachmentRejectedException(AttachmentProblem.ownerMissing);
      }
      final List<AttachmentLink> live =
          await (_db.select(_db.attachmentLinks)..where(
                (l) =>
                    l.ownerType.equals(ownerType) &
                    l.ownerId.equals(ownerId) &
                    l.isDeleted.equals(false),
              ))
              .get();
      if (live.length >= AppConstants.linksPerItem) {
        throw const AttachmentRejectedException(AttachmentProblem.limitReached);
      }
      final String id = _newId();
      final String now = _clock().toUtc().toIso8601String();
      await _db
          .into(_db.attachmentLinks)
          .insert(
            AttachmentLinksCompanion.insert(
              id: id,
              ownerType: ownerType,
              ownerId: ownerId,
              url: cleanUrl,
              description: cleanDescription,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _outbox.enqueue(
        entity: SyncEntity.link,
        op: SyncOp.upsert,
        entityId: id,
        data: <String, Object?>{
          'owner_type': ownerType,
          'owner_id': ownerId,
          'url': cleanUrl,
          'description': cleanDescription,
          'client_updated_at': now,
        },
      );
      return id;
    });
  }

  /// Menghapus tautan: ditandai hapus lalu mutasi hapus dikirim.
  Future<void> delete(String id) {
    return _db.transaction(() async {
      final String now = _clock().toUtc().toIso8601String();
      final int changed =
          await (_db.update(_db.attachmentLinks)..where(
                (l) => l.id.equals(id) & l.isDeleted.equals(false),
              ))
              .write(
                AttachmentLinksCompanion(
                  isDeleted: const Value(true),
                  updatedAt: Value(now),
                ),
              );
      if (changed == 0) {
        return;
      }
      await _outbox.enqueue(
        entity: SyncEntity.link,
        op: SyncOp.delete,
        entityId: id,
      );
    });
  }
}
