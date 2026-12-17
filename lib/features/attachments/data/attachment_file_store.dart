import 'dart:io';

/// Penyimpanan berkas lampiran di folder privat aplikasi (RULE-P031). Satu
/// berkas per lampiran, bernama sama dengan ID lampiran (UUID): menjadi
/// salinan yang menunggu diunggah, lalu cache unduhan. Isi dan nama berkas
/// tidak pernah dicatat di log (RULE-P040).
class AttachmentFileStore {
  /// [root] memberi folder induk (di aplikasi: folder dukungan aplikasi);
  /// berkas ada di subfolder `attachments`.
  AttachmentFileStore(this._root);

  final Future<Directory> Function() _root;

  Future<Directory> _directory() async {
    final Directory parent = await _root();
    final Directory dir = Directory(
      '${parent.path}${Platform.pathSeparator}attachments',
    );
    await dir.create(recursive: true);
    return dir;
  }

  Future<File> fileFor(String id) async {
    final Directory dir = await _directory();
    return File('${dir.path}${Platform.pathSeparator}$id');
  }

  Future<bool> exists(String id) async => (await fileFor(id)).exists();

  /// Menyalin berkas pilihan pengguna ke penyimpanan privat.
  Future<void> copyIn(String id, String sourcePath) async {
    final File target = await fileFor(id);
    await File(sourcePath).copy(target.path);
  }

  /// Menulis hasil unduhan; berkas parsial tidak pernah terlihat.
  Future<File> writeBytes(String id, List<int> bytes) async {
    final File target = await fileFor(id);
    final File temp = File('${target.path}.part');
    await temp.writeAsBytes(bytes, flush: true);
    return temp.rename(target.path);
  }

  Future<void> delete(String id) async {
    final File file = await fileFor(id);
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Membuang berkas yang tidak punya baris lampiran. Berkas yang lebih muda
  /// dari [minAge] dibiarkan: salinannya bisa baru ditulis dan barisnya
  /// belum ada.
  Future<void> deleteExcept(
    Set<String> keepIds, {
    required Duration minAge,
  }) async {
    final Directory dir = await _directory();
    final DateTime cutoff = DateTime.now().subtract(minAge);
    await for (final FileSystemEntity entity in dir.list()) {
      if (entity is! File) {
        continue;
      }
      final String name = entity.uri.pathSegments.last;
      final String id = name.endsWith('.part')
          ? name.substring(0, name.length - 5)
          : name;
      if (keepIds.contains(id)) {
        continue;
      }
      final DateTime modified = await entity.lastModified();
      if (modified.isAfter(cutoff)) {
        continue;
      }
      await entity.delete();
    }
  }

  /// Membuang semua berkas (keluar akun, Architecture 6.5).
  Future<void> clearAll() async {
    final Directory dir = await _directory();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }
}
