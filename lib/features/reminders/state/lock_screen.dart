import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keadaan layar kunci untuk pengingat layar penuh (mockup 29). Sisi Android
/// ada di `MainActivity`. Di-override pada pengujian.
class LockScreen {
  const LockScreen();

  static const MethodChannel _channel = MethodChannel('relaxplan/lock_screen');

  /// `true` satu kali bila aplikasi dibuka dari notifikasi saat HP terkunci.
  Future<bool> takeLockedLaunch() => _invoke('takeLockedLaunch');

  /// Berhenti tampil di atas layar kunci.
  Future<void> release() => _invoke('release');

  /// Meminta pengguna membuka kunci; `false` bila dibatalkan.
  Future<bool> unlock() => _invoke('unlock', fallback: true);

  /// Android 14 ke atas: membuka pengaturan izin layar penuh bila belum ada.
  Future<void> requestFullScreenPermission() async {
    try {
      await FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestFullScreenIntentPermission();
    } on PlatformException {
      // Pengguna dapat mencoba lagi dari Pengaturan.
    }
  }

  Future<bool> _invoke(String method, {bool fallback = false}) async {
    try {
      return await _channel.invokeMethod<bool>(method) ?? fallback;
    } on PlatformException {
      return fallback;
    } on MissingPluginException {
      return fallback;
    }
  }
}

final Provider<LockScreen> lockScreenProvider = Provider<LockScreen>(
  (ref) => const LockScreen(),
);
