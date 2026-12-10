import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/onboarding/data/onboarding_preferences.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';

/// Di-override pada pengujian.
final Provider<OnboardingPreferences> onboardingPreferencesProvider =
    Provider<OnboardingPreferences>(
      (ref) =>
          SharedOnboardingPreferences(ref.watch(sharedPreferencesProvider)),
    );

/// `true` selama Onboarding (SCR-P02) belum dilihat atau dilewati di
/// perangkat ini. Router membawa tamu ke slide lebih dulu, lalu ke Masuk
/// atau Daftar (Design bagian 6).
class OnboardingPendingNotifier extends Notifier<bool> {
  @override
  bool build() => !ref.watch(onboardingPreferencesProvider).onboardingDone;

  /// Menandai selesai ("Lewati" juga dihitung selesai).
  Future<void> complete() async {
    await ref.read(onboardingPreferencesProvider).markOnboardingDone();
    state = false;
  }
}

final NotifierProvider<OnboardingPendingNotifier, bool>
onboardingPendingProvider = NotifierProvider<OnboardingPendingNotifier, bool>(
  OnboardingPendingNotifier.new,
);
