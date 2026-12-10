import 'package:relaxplan/core/config/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Penanda Onboarding (SCR-P02). Non-sensitif, jadi boleh di
/// `shared_preferences` (RULE-P031); berlaku per perangkat dan tidak
/// dihapus saat keluar akun, supaya slide hanya tampil sekali.
abstract interface class OnboardingPreferences {
  /// Slide sudah dilihat sampai akhir atau dilewati.
  bool get onboardingDone;

  Future<void> markOnboardingDone();
}

class SharedOnboardingPreferences implements OnboardingPreferences {
  SharedOnboardingPreferences(this._prefs);

  final SharedPreferences _prefs;

  @override
  bool get onboardingDone =>
      _prefs.getBool(AppConstants.prefOnboardingDone) ?? false;

  @override
  Future<void> markOnboardingDone() =>
      _prefs.setBool(AppConstants.prefOnboardingDone, true);
}
