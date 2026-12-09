import 'package:android_intent_plus/android_intent.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:relaxplan/core/notifications/reminder_permissions.dart';

/// Implementasi [SystemSettingsLauncher] dengan `android_intent_plus`.
///
/// Hanya membuka layar pengaturan publik. `ACTION_REQUEST_IGNORE_BATTERY_
/// OPTIMIZATIONS` sengaja tidak dipakai: ia membutuhkan izin
/// `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` yang dibatasi kebijakan Play dan
/// dilarang RULE-P041. Layar OEM (Xiaomi, Oppo) tidak dibuka lewat
/// komponen internal; panduannya berupa teks (Architecture 6.12).
class AndroidSettingsLauncher implements SystemSettingsLauncher {
  AndroidSettingsLauncher({Future<String> Function()? packageName})
    : _packageName = packageName ?? _readPackageName;

  static const String _batteryAction =
      'android.settings.IGNORE_BATTERY_OPTIMIZATION_SETTINGS';
  static const String _appDetailsAction =
      'android.settings.APPLICATION_DETAILS_SETTINGS';

  final Future<String> Function() _packageName;

  static Future<String> _readPackageName() async {
    final PackageInfo info = await PackageInfo.fromPlatform();
    return info.packageName;
  }

  @override
  Future<bool> openBatterySettings() =>
      _launch(const AndroidIntent(action: _batteryAction));

    @override
    Future<bool> openAppDetails() async {
      try {
        final String package = await _packageName();
        return await _launch(
          AndroidIntent(action: _appDetailsAction, data: 'package:$package'),
        );
      } on Object {
        return false;
      }
    }

  Future<bool> _launch(AndroidIntent intent) async {
    try {
      await intent.launch();
      return true;
    } on Object {
      // Layar tidak ada di perangkat ini; pemanggil menampilkan petunjuk
      // manual (tanpa mencatat apa pun, RULE-P040).
      return false;
    }
  }
}
