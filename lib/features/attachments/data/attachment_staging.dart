import 'package:relaxplan/features/attachments/data/attachment_values.dart';

/// Berkas yang dipilih di formulir tetapi belum diantre ke
/// `AttachmentRepository` (tugas baru belum ada di basis data, jadi
/// pemiliknya belum sah). Diantre setelah tugas tersimpan.
class StagedAttachment {
  const StagedAttachment({
    required this.path,
    required this.name,
    required this.sizeBytes,
  });

  final String path;
  final String name;
  final int sizeBytes;
}

/// Hasil sheet Lampiran: berkas baru yang menunggu disimpan dan ID lampiran
/// tersimpan yang akan dihapus. Tidak ada yang ditulis sebelum formulir
/// disimpan.
class AttachmentSelection {
  const AttachmentSelection({
    this.staged = const <StagedAttachment>[],
    this.removedIds = const <String>{},
  });

  final List<StagedAttachment> staged;
  final Set<String> removedIds;

  bool get isEmpty => staged.isEmpty && removedIds.isEmpty;
}

/// Pemeriksaan awal berkas pilihan, urutannya sama dengan
/// `AttachmentRepository.addFile` agar alasan penolakan konsisten.
abstract final class AttachmentStaging {
  static AttachmentProblem? check({
    required String name,
    required int sizeBytes,
    required int currentCount,
    required int maxBytes,
    required int maxCount,
  }) {
    if (AttachmentTypes.mimeForName(name) == null) {
      return AttachmentProblem.unsupportedType;
    }
    if (sizeBytes < 1) {
      return AttachmentProblem.empty;
    }
    if (sizeBytes > maxBytes) {
      return AttachmentProblem.tooLarge;
    }
    if (currentCount >= maxCount) {
      return AttachmentProblem.limitReached;
    }
    return null;
  }
}
