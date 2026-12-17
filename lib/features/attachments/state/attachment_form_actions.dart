import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/attachments/data/attachment_staging.dart';
import 'package:relaxplan/features/attachments/data/link_repository.dart';
import 'package:relaxplan/features/attachments/state/attachment_picker.dart';
import 'package:relaxplan/features/attachments/state/attachment_providers.dart';

/// Menerapkan pilihan sheet Lampiran setelah pemiliknya (catatan) tersimpan:
/// hapus yang dilepas, lalu antre berkas dan simpan tautan baru. Gagal satu tidak menghentikan
/// yang lain; mengembalikan false bila ada yang gagal.
abstract final class AttachmentFormActions {
  static Future<bool> apply(
    WidgetRef ref, {
    required String ownerType,
    required String ownerId,
    required AttachmentSelection selection,
  }) async {
    bool allOk = true;
    try {
      final repository = ref.read(attachmentRepositoryProvider);
      final AttachmentPicker picker = ref.read(attachmentPickerProvider);
      for (final String id in selection.removedIds) {
        try {
          await repository.remove(id);
        } on Object {
          allOk = false;
        }
      }
      for (final StagedAttachment file in selection.staged) {
        try {
          await repository.addFile(
            ownerType: ownerType,
            ownerId: ownerId,
            sourcePath: file.path,
            displayName: file.name,
          );
        } on Object {
          allOk = false;
        }
      }
      if (selection.staged.isNotEmpty) {
        await picker.clearTemporaryFiles();
      }
      final LinkRepository links = ref.read(linkRepositoryProvider);
      for (final String id in selection.removedLinkIds) {
        try {
          await links.delete(id);
        } on Object {
          allOk = false;
        }
      }
      for (final StagedLink link in selection.stagedLinks) {
        try {
          await links.add(
            ownerType: ownerType,
            ownerId: ownerId,
            url: link.url,
            description: link.description,
          );
        } on Object {
          allOk = false;
        }
      }
    } on Object {
      allOk = false;
    }
    return allOk;
  }
}
