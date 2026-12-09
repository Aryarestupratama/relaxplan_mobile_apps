import 'package:relaxplan/core/config/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Penanda ringan alur penyiapan pengingat (SCR-P07). Non-sensitif, jadi
/// boleh di `shared_preferences` (RULE-P031); berlaku per perangkat.
abstract interface class SetupPreferences {
  /// Layar Penyiapan sudah selesai atau dilewati.
  bool get setupDone;

  /// Dialog izin notifikasi pernah ditampilkan. Setelah itu, penolakan
  /// diarahkan ke pengaturan sistem, bukan dialog kedua.
  bool get notificationAsked;

  Future<void> markSetupDone();

  Future<void> markNotificationAsked();
}

class SharedSetupPreferences implements SetupPreferences {
  SharedSetupPreferences(this._prefs);

  final SharedPreferences _prefs;

  @override
  bool get setupDone => _prefs.getBool(AppConstants.prefSetupDone) ?? false;

  @override
  bool get notificationAsked =>
      _prefs.getBool(AppConstants.prefNotificationAsked) ?? false;

  @override
  Future<void> markSetupDone() =>
      _prefs.setBool(AppConstants.prefSetupDone, true);

  @override
  Future<void> markNotificationAsked() =>
      _prefs.setBool(AppConstants.prefNotificationAsked, true);
}
