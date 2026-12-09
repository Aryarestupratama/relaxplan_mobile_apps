import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:relaxplan/core/notifications/reminder_permissions.dart';

/// Implementasi [ReminderPermissions] di atas `flutter_local_notifications`
/// (Android saja pada Fase 1). Tipis dan tanpa logika produk; alur dan
/// penjelasannya ada di `ReminderSetupController`.
class LocalNotificationPermissions implements ReminderPermissions {
  LocalNotificationPermissions({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<ReminderPermissionStatus> read() async {
    final AndroidFlutterLocalNotificationsPlugin? android = _android;
    final bool? notifications = await android?.areNotificationsEnabled();
    final bool? exact = await android?.canScheduleExactNotifications();
    return ReminderPermissionStatus(
      notificationsEnabled: notifications ?? false,
      exactAlarmsAllowed: exact ?? false,
    );
  }

  @override
  Future<bool> requestNotifications() async {
    final bool? granted = await _android?.requestNotificationsPermission();
    return granted ?? false;
  }

  @override
  Future<bool> requestExactAlarms() async {
    final bool? granted = await _android?.requestExactAlarmsPermission();
    return granted ?? false;
  }

  @override
  Future<bool> openNotificationSettings() async {
    final bool? opened = await _android?.openAppNotificationSettings();
    return opened ?? false;
  }
}
