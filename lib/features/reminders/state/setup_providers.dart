import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/notifications/android_settings_launcher.dart';
import 'package:relaxplan/core/notifications/local_notification_permissions.dart';
import 'package:relaxplan/core/notifications/reminder_permissions.dart';
import 'package:relaxplan/features/reminders/data/setup_preferences.dart';
import 'package:relaxplan/features/reminders/state/reminder_triggers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `shared_preferences` dibaca sekali di `bootstrap` agar penanda dapat
/// dibaca serempak (router memutuskan layar Penyiapan tanpa menunggu).
/// Di-override di `bootstrap` dan pada pengujian.
final Provider<SharedPreferences> sharedPreferencesProvider =
    Provider<SharedPreferences>((ref) {
      throw UnimplementedError(
        'sharedPreferencesProvider harus di-override di bootstrap.',
      );
    });

final Provider<SetupPreferences> setupPreferencesProvider =
    Provider<SetupPreferences>(
      (ref) => SharedSetupPreferences(ref.watch(sharedPreferencesProvider)),
    );

/// Izin notifikasi dan alarm tepat. Di-override pada pengujian.
final Provider<ReminderPermissions> reminderPermissionsProvider =
    Provider<ReminderPermissions>((ref) => LocalNotificationPermissions());

/// Pembuka layar pengaturan sistem. Di-override pada pengujian.
final Provider<SystemSettingsLauncher> systemSettingsLauncherProvider =
    Provider<SystemSettingsLauncher>((ref) => AndroidSettingsLauncher());

/// Meminta penjadwalan ulang pengingat (mis. setelah izin berubah, supaya
/// mode tepat atau tidak tepat ikut diperbarui). Di-override pada pengujian.
final Provider<void Function()> reminderReplanRequestProvider =
    Provider<void Function()>(
      (ref) =>
          () => ref.read(reminderTriggersProvider).request(),
    );

/// `true` selama layar Penyiapan (SCR-P07) belum selesai atau dilewati.
/// Router mengarahkan pengguna yang baru masuk ke layar itu satu kali.
class SetupPendingNotifier extends Notifier<bool> {
  @override
  bool build() => !ref.watch(setupPreferencesProvider).setupDone;

  /// Menandai Penyiapan selesai atau dilewati ("Nanti saja" juga
  /// dihitung selesai; kartu di Beranda mengingatkan dengan lembut).
  Future<void> complete() async {
    await ref.read(setupPreferencesProvider).markSetupDone();
    state = false;
  }
}

final NotifierProvider<SetupPendingNotifier, bool> setupPendingProvider =
    NotifierProvider<SetupPendingNotifier, bool>(SetupPendingNotifier.new);
