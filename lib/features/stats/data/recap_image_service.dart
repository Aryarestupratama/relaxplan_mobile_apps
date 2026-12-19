import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:relaxplan/core/notifications/android_settings_launcher.dart';
import 'package:share_plus/share_plus.dart';

/// Tujuan kartu rekap: sheet bagikan sistem (satu tombol "Bagikan") atau
/// simpan ke galeri (FR-P054, OQ-P152).
enum RecapShareAction { system, gallery }

/// Hasil simpan ke galeri. [denied] = izin penyimpanan ditolak (hanya
/// mungkin di Android 8 dan 9; Android 10+ tidak butuh izin).
enum RecapSaveResult { saved, denied, failed }

/// Membagikan atau menyimpan gambar kartu rekap (FR-P054). Gambar dibuat di
/// perangkat dan hanya keluar atas ketukan pengguna (RULE-P031). Berupa
/// antarmuka supaya tes tidak menyentuh plugin.
abstract class RecapImageService {
  /// Membuka sheet bagikan sistem. `false` bila gagal.
  Future<bool> share(Uint8List png, {required String fileName});

  /// Menyimpan ke galeri. Izin diminta di sini, hanya saat pengguna memilih
  /// simpan.
  Future<RecapSaveResult> saveToGallery(Uint8List png);

  /// Membuka info aplikasi di pengaturan sistem. `false` bila gagal.
  Future<bool> openAppSettings();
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
  Future<RecapSaveResult> saveToGallery(Uint8List png) async {
    try {
      if (!await Gal.hasAccess() && !await Gal.requestAccess()) {
        return RecapSaveResult.denied;
      }
      await Gal.putImageBytes(png);
      return RecapSaveResult.saved;
    } on GalException catch (e) {
      return e.type == GalExceptionType.accessDenied
          ? RecapSaveResult.denied
          : RecapSaveResult.failed;
    } on Object {
      return RecapSaveResult.failed;
    }
  }

  @override
  Future<bool> openAppSettings() => AndroidSettingsLauncher().openAppDetails();
}

final recapImageServiceProvider = Provider<RecapImageService>(
  (ref) => const PluginRecapImageService(),
);
