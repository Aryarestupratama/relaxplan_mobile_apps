import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/features/reminders/data/setup_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('bawaan: belum selesai dan belum pernah diminta', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SetupPreferences prefs = SharedSetupPreferences(
      await SharedPreferences.getInstance(),
    );
    expect(prefs.setupDone, isFalse);
    expect(prefs.notificationAsked, isFalse);
  });

  test('menulis dan membaca penanda', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences raw = await SharedPreferences.getInstance();
    final SetupPreferences prefs = SharedSetupPreferences(raw);
    await prefs.markSetupDone();
    await prefs.markNotificationAsked();

    expect(prefs.setupDone, isTrue);
    expect(prefs.notificationAsked, isTrue);
    expect(raw.getBool(AppConstants.prefSetupDone), isTrue);
    expect(raw.getBool(AppConstants.prefNotificationAsked), isTrue);
  });
}
