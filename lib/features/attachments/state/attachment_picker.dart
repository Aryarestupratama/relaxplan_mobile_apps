import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';

/// Satu berkas hasil pemilih sistem.
typedef PickedAttachment = ({String path, String name, int sizeBytes});

/// Pemilih berkas. Dipisah agar pengujian tidak memanggil plugin.
abstract class AttachmentPicker {
  /// Daftar berkas pilihan; kosong bila pengguna membatalkan.
  Future<List<PickedAttachment>> pick();

  /// Membuang salinan sementara milik pemilih (RULE-P031).
  Future<void> clearTemporaryFiles();
}

/// Pemilih sistem (`file_picker`): tidak meminta izin penyimpanan
/// (RULE-P041, OQ-P83). Hanya tipe yang diterima server yang bisa dipilih.
class SystemAttachmentPicker implements AttachmentPicker {
  const SystemAttachmentPicker();

  @override
  Future<List<PickedAttachment>> pick() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: AttachmentTypes.extensions,
      allowMultiple: true,
    );
    if (result == null) {
      return const <PickedAttachment>[];
    }
    return <PickedAttachment>[
      for (final PlatformFile file in result.files)
        if (file.path != null)
          (path: file.path!, name: file.name, sizeBytes: file.size),
    ];
  }

  @override
  Future<void> clearTemporaryFiles() async {
    try {
      await FilePicker.platform.clearTemporaryFiles();
    } on Object {
      // Pembersihan hanya perawatan; gagal tidak boleh mengganggu simpan.
    }
  }
}

final Provider<AttachmentPicker> attachmentPickerProvider =
    Provider<AttachmentPicker>((ref) => const SystemAttachmentPicker());
