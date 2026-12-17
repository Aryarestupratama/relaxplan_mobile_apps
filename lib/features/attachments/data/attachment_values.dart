/// Pemilik lampiran (Schema ENT-P09 dan ENT-P11).
abstract final class AttachmentOwner {
  static const String task = 'task';
  static const String note = 'note';
}

/// Keadaan kirim satu lampiran berkas (kolom `transfer_state`).
abstract final class AttachmentTransfer {
  /// Ada di server (cache lokal mungkin belum ada).
  static const String synced = 'synced';

  /// Menunggu diunggah; berkasnya ada di penyimpanan lokal.
  static const String queued = 'queued';

  /// Ditolak server; pengguna mengulang atau membuangnya.
  static const String failed = 'failed';

  /// Dihapus pengguna; menunggu DELETE ke server. Tidak ditampilkan.
  static const String deleting = 'deleting';
}

/// Tipe berkas yang boleh dilampirkan (OQ-P81: jpeg, png, pdf, xlsx, docx).
/// Server tetap memeriksa isi berkas; ini hanya pemeriksaan awal dari
/// ekstensi agar pengguna tidak menunggu unggahan yang pasti ditolak.
abstract final class AttachmentTypes {
  static const Map<String, String> _mimeByExtension = <String, String>{
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'pdf': 'application/pdf',
    'xlsx':
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'docx':
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  };

  /// Ekstensi yang boleh dipilih (tanpa titik), untuk filter pemilih berkas.
  static List<String> get extensions =>
      _mimeByExtension.keys.toList(growable: false);

  /// Tipe MIME dari ekstensi [fileName], atau `null` bila tidak didukung.
  static String? mimeForName(String fileName) {
    final int dot = fileName.lastIndexOf('.');
    if (dot < 0 || dot == fileName.length - 1) {
      return null;
    }
    return _mimeByExtension[fileName.substring(dot + 1).toLowerCase()];
  }
}

/// Alasan lampiran atau tautan ditolak di sisi klien (sebelum antrean).
/// Teks tampilannya dipasang di TASK-P101 (`AppTexts`).
enum AttachmentProblem {
  /// Tugas atau catatan pemilik tidak ada (atau sudah dihapus).
  ownerMissing,
  unsupportedType,
  empty,
  tooLarge,

  /// Sudah 3 berkas (atau 10 tautan) pada pemilik ini.
  limitReached,

  /// Berkas sumber tidak bisa dibaca.
  fileUnreadable,
  invalidUrl,
  descriptionMissing,
  descriptionTooLong,
}

class AttachmentRejectedException implements Exception {
  const AttachmentRejectedException(this.problem);

  final AttachmentProblem problem;

  /// Tanpa nama berkas atau tautan (RULE-P040).
  @override
  String toString() => 'AttachmentRejectedException(${problem.name})';
}

/// Nama berkas aman untuk disimpan: tanpa jalur dan karakter kontrol, maks.
/// 200 karakter (sama dengan server). Kosong menjadi `berkas`.
String cleanAttachmentName(String raw, {required int maxChars}) {
  String name = raw.replaceAll('\\', '/');
  name = name.substring(name.lastIndexOf('/') + 1);
  name = name.replaceAll(RegExp(r'[\x00-\x1F\x7F"<>|:*?]'), '').trim();
  if (name.isEmpty || name == '.' || name == '..') {
    return 'berkas';
  }
  if (name.length > maxChars) {
    name = name.substring(name.length - maxChars);
  }
  return name;
}
