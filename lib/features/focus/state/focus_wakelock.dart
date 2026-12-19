import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Menjaga layar tetap menyala selama timer Fokus berjalan (FR-P053).
/// Berupa antarmuka supaya tes tidak menyentuh plugin.
abstract class FocusWakelock {
  Future<void> set({required bool enabled});
}

/// Memakai `wakelock_plus`. Kegagalan plugin tidak boleh mengganggu timer:
/// layar hanya mengikuti pengaturan tidur perangkat seperti biasa.
class PluginFocusWakelock implements FocusWakelock {
  const PluginFocusWakelock();

  @override
  Future<void> set({required bool enabled}) async {
    try {
      await WakelockPlus.toggle(enable: enabled);
    } on Object {
      // Diabaikan dengan sengaja.
    }
  }
}

final focusWakelockProvider = Provider<FocusWakelock>(
  (ref) => const PluginFocusWakelock(),
);
