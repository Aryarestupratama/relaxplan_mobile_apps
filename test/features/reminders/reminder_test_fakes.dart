import 'package:relaxplan/core/notifications/reminder_permissions.dart';
import 'package:relaxplan/features/reminders/data/setup_preferences.dart';

/// Izin palsu: [notifications] dan [exact] dapat diubah, dan setiap
/// panggilan dicatat di [calls].
class FakeReminderPermissions implements ReminderPermissions {
  FakeReminderPermissions({
    this.notifications = false,
    this.exact = false,
    this.grantOnRequest = true,
    this.grantExactOnRequest = true,
    this.settingsOpens = true,
  });

  bool notifications;
  bool exact;
  bool grantOnRequest;
  bool grantExactOnRequest;
  bool settingsOpens;
  final List<String> calls = <String>[];

  @override
  Future<ReminderPermissionStatus> read() async {
    calls.add('read');
    return ReminderPermissionStatus(
      notificationsEnabled: notifications,
      exactAlarmsAllowed: exact,
    );
  }

  @override
  Future<bool> requestNotifications() async {
    calls.add('requestNotifications');
    notifications = grantOnRequest;
    return notifications;
  }

  @override
  Future<bool> requestExactAlarms() async {
    calls.add('requestExactAlarms');
    exact = grantExactOnRequest;
    return exact;
  }

  @override
  Future<bool> openNotificationSettings() async {
    calls.add('openNotificationSettings');
    return settingsOpens;
  }
}

class FakeSettingsLauncher implements SystemSettingsLauncher {
  FakeSettingsLauncher({this.batteryOpens = true, this.appDetailsOpens = true});

  bool batteryOpens;
  bool appDetailsOpens;
  final List<String> calls = <String>[];

  @override
  Future<bool> openBatterySettings() async {
    calls.add('battery');
    return batteryOpens;
  }

  @override
  Future<bool> openAppDetails() async {
    calls.add('appDetails');
    return appDetailsOpens;
  }
}

class FakeSetupPreferences implements SetupPreferences {
  FakeSetupPreferences({
    this.setupDone = false,
    this.notificationAsked = false,
  });

  @override
  bool setupDone;
  @override
  bool notificationAsked;

  @override
  Future<void> markSetupDone() async => setupDone = true;

  @override
  Future<void> markNotificationAsked() async => notificationAsked = true;
}
