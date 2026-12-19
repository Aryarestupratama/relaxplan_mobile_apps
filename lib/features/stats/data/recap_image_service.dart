import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

/// Membagikan atau menyimpan gambar kartu rekap (FR-P054). Gambar dibuat di
/// perangkat dan hanya keluar atas ketukan pengguna (RULE-P031). Berupa
/// antarmuka supaya tes tidak menyentuh plugin.
abstract class RecapImageService {
  /// Membuka sheet bagikan sistem. `false` bila gagal.
  Future<bool> share(Uint8List png, {required String fileName});

  /// Menyimpan ke galeri. `false` bila gagal (mis. izin ditolak).
  Future<bool> saveToGallery(Uint8List png);
}

class PluginRecapImageService implements RecapImageService {
  const PluginRecapImageService();

  @override
  Future<bool> share(Uint8List png, {required String fileName}) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[
            XFile.fromData(png, mimeType: 'image/png', name: fileName),
          ],
          fileNameOverrides: <String>[fileName],
        ),
      );
      return true;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> saveToGallery(Uint8List png) async {
    try {
      await Gal.putImageBytes(png);
      return true;
    } on Object {
      return false;
    }
  }
}

final recapImageServiceProvider = Provider<RecapImageService>(
  (ref) => const PluginRecapImageService(),
);
