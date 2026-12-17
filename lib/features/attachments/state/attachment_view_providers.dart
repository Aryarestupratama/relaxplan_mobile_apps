import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';

/// Pemilik lampiran: jenis ([AttachmentOwner]) dan ID-nya.
typedef AttachmentOwnerKey = ({String type, String id});

/// Lampiran berkas satu pemilik (tugas atau catatan), terlama dulu; yang
/// sedang dihapus disembunyikan. Hanya membaca basis data lokal.
final attachmentsOfOwnerProvider = StreamProvider.autoDispose
    .family<List<Attachment>, AttachmentOwnerKey>((ref, owner) {
      final AppDatabase db = ref.watch(appDatabaseProvider);
      return (db.select(db.attachments)
            ..where(
              (a) =>
                  a.ownerType.equals(owner.type) &
                  a.ownerId.equals(owner.id) &
                  a.transferState.equals(AttachmentTransfer.deleting).not(),
            )
            ..orderBy(<OrderClauseGenerator<$AttachmentsTable>>[
              (a) => OrderingTerm.asc(a.createdAt),
              (a) => OrderingTerm.asc(a.id),
            ]))
          .watch();
    });

/// Satu lampiran menurut ID; null bila tidak ada atau sedang dihapus.
final attachmentByIdProvider = StreamProvider.autoDispose
    .family<Attachment?, String>((ref, id) {
      final AppDatabase db = ref.watch(appDatabaseProvider);
      return (db.select(db.attachments)
            ..where(
              (a) =>
                  a.id.equals(id) &
                  a.transferState.equals(AttachmentTransfer.deleting).not(),
            ))
          .watchSingleOrNull();
    });

/// Membuka berkas dengan aplikasi lain (OQ-P84). Dipisah agar pengujian
/// tidak memanggil plugin.
abstract class AttachmentOpener {
  /// True bila ada aplikasi yang membukanya.
  Future<bool> open(String path, String mime);
}

class SystemAttachmentOpener implements AttachmentOpener {
  const SystemAttachmentOpener();

  @override
  Future<bool> open(String path, String mime) async {
    final OpenResult result = await OpenFilex.open(path, type: mime);
    return result.type == ResultType.done;
  }
}

final Provider<AttachmentOpener> attachmentOpenerProvider =
    Provider<AttachmentOpener>((ref) => const SystemAttachmentOpener());
