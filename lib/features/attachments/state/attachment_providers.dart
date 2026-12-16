import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/features/attachments/data/attachment_repository.dart';
import 'package:relaxplan/features/attachments/data/link_repository.dart';
import 'package:relaxplan/features/attachments/state/attachment_file_providers.dart';
import 'package:relaxplan/features/sync/state/sync_controller.dart';

/// Lampiran berkas. Unggah dan hapus memicu sinkron lewat
/// `SyncController.scheduleAfterMutation` (penundaan dan jeda ada di sana).
final Provider<AttachmentRepository> attachmentRepositoryProvider =
    Provider<AttachmentRepository>(
      (ref) => AttachmentRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(apiClientProvider),
        ref.watch(attachmentFileStoreProvider),
        clock: ref.watch(clockProvider),
        newId: ref.watch(idGeneratorProvider),
        onWorkQueued: () =>
            ref.read(syncControllerProvider.notifier).scheduleAfterMutation(),
      ),
    );

/// Tautan lampiran (entitas sinkron `link`; antreannya sudah memicu sinkron
/// lewat `pendingMutationCountProvider`).
final Provider<LinkRepository> linkRepositoryProvider =
    Provider<LinkRepository>(
      (ref) => LinkRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(outboxProvider),
        clock: ref.watch(clockProvider),
        newId: ref.watch(idGeneratorProvider),
      ),
    );

/// Pemilik lampiran: jenis (`AttachmentOwner`) dan ID tugas atau catatan.
typedef AttachmentOwnerKey = ({String type, String id});

/// Lampiran berkas satu pemilik.
final attachmentsForOwnerProvider = StreamProvider.autoDispose
    .family<List<Attachment>, AttachmentOwnerKey>(
      (ref, owner) => ref
          .watch(attachmentRepositoryProvider)
          .watchForOwner(owner.type, owner.id),
    );

/// Tautan satu pemilik.
final linksForOwnerProvider = StreamProvider.autoDispose
    .family<List<AttachmentLink>, AttachmentOwnerKey>(
      (ref, owner) => ref
          .watch(linkRepositoryProvider)
          .watchForOwner(owner.type, owner.id),
    );
