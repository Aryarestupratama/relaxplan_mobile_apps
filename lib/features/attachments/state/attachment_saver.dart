import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Menyimpan satu berkas lampiran ke tempat pilihan pengguna (Unduh;
/// RULE-P031, keputusan founder 2026-12-17). Dipisah agar pengujian tidak
/// memanggil plugin.
abstract class AttachmentSaver {
  /// Alamat hasil simpan, atau null bila pengguna membatalkan dialog.
  Future<String?> save(String fileName, Uint8List bytes);
}

/// Dialog simpan sistem (`file_picker`): pengguna memilih lokasinya sendiri,
/// tanpa izin penyimpanan.
class SystemAttachmentSaver implements AttachmentSaver {
  const SystemAttachmentSaver();

  @override
  Future<String?> save(String fileName, Uint8List bytes) {
    return FilePicker.platform.saveFile(fileName: fileName, bytes: bytes);
  }
}

final Provider<AttachmentSaver> attachmentSaverProvider =
    Provider<AttachmentSaver>((ref) => const SystemAttachmentSaver());
