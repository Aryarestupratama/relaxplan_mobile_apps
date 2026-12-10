import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/features/onboarding/data/onboarding_preferences.dart';
import 'package:relaxplan/features/onboarding/state/onboarding_providers.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('bawaan: Onboarding belum dilihat', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final OnboardingPreferences prefs = SharedOnboardingPreferences(
      await SharedPreferences.getInstance(),
    );
    expect(prefs.onboardingDone, isFalse);
  });

  test('menulis dan membaca penanda', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences raw = await SharedPreferences.getInstance();
    final OnboardingPreferences prefs = SharedOnboardingPreferences(raw);
    await prefs.markOnboardingDone();

    expect(prefs.onboardingDone, isTrue);
    expect(raw.getBool(AppConstants.prefOnboardingDone), isTrue);
  });

  test('onboardingPendingProvider mengikuti penanda dan complete()', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences raw = await SharedPreferences.getInstance();
    final ProviderContainer container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(raw)],
    );
    addTearDown(container.dispose);

    expect(container.read(onboardingPendingProvider), isTrue);
    await container.read(onboardingPendingProvider.notifier).complete();
    expect(container.read(onboardingPendingProvider), isFalse);
    expect(raw.getBool(AppConstants.prefOnboardingDone), isTrue);
  });

  test('penanda yang sudah ada: tidak tertunda', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppConstants.prefOnboardingDone: true,
    });
    final SharedPreferences raw = await SharedPreferences.getInstance();
    final ProviderContainer container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(raw)],
    );
    addTearDown(container.dispose);

    expect(container.read(onboardingPendingProvider), isFalse);
  });
}
