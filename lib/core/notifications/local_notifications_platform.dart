import 'dart:async';
import 'dart:ui' show Color;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/notifications/focus_alarm_platform.dart';
import 'package:relaxplan/core/notifications/reminder_channel.dart';
import 'package:relaxplan/core/notifications/reminder_payload.dart';
import 'package:relaxplan/core/notifications/reminder_platform.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_colors.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Implementasi [ReminderPlatform] di atas `flutter_local_notifications`
/// (Android saja pada Fase 1). Sengaja tipis dan tanpa logika produk; logika
/// ada di `ReminderPlanner` dan `ReminderScheduler`.
///
/// Tidak pernah meminta izin: permintaan izin dan penjelasannya milik
/// TASK-P041 (RULE-P041, RULE-P074).
class LocalNotificationsPlatform
    implements ReminderPlatform, FocusAlarmPlatform {
  LocalNotificationsPlatform({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  /// Ikon kecil notifikasi: `android/app/src/main/res/drawable`.
  static const String _smallIcon = 'ic_stat_reminder';

  /// Warna lingkaran ikon dan nama aplikasi di notifikasi sistem.
  static final Color _accent = RbColors.light.primary;

  final FlutterLocalNotificationsPlugin _plugin;
  final StreamController<String> _taps = StreamController<String>.broadcast();
  Future<void>? _initializing;
  bool _launchChecked = false;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<void> initialize() async {
    final Future<void>? ongoing = _initializing;
    if (ongoing != null) {
      return ongoing;
    }
    final Future<void> run = _initializeOnce();
    _initializing = run;
    try {
      await run;
    } on Object {
      // Percobaan berikutnya mulai dari awal.
      _initializing = null;
      rethrow;
    }
  }

  Future<void> _initializeOnce() async {
    tz_data.initializeTimeZones();
    await _syncLocalTimezone();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_smallIcon),
      ),
      onDidReceiveNotificationResponse: _onResponse,
    );
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(
        ReminderChannel.deadline.id,
        AppTexts.reminderChannelDeadlineName,
        description: AppTexts.reminderChannelDeadlineDescription,
        importance: Importance.high,
      ),
    );
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(
        ReminderChannel.focus.id,
        AppTexts.focusChannelName,
        description: AppTexts.focusChannelDescription,
        importance: Importance.high,
      ),
    );
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(
        ReminderChannel.event.id,
        AppTexts.eventChannelName,
        description: AppTexts.eventChannelDescription,
        importance: Importance.high,
      ),
    );
    // Pengingat tidur (TASK-P077): lembut, tanpa heads-up.
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(
        ReminderChannel.sleep.id,
        AppTexts.sleepChannelName,
        description: AppTexts.sleepChannelDescription,
        importance: Importance.defaultImportance,
      ),
    );
    // Pesan tengah tidur: tanpa suara, tanpa getar, tanpa heads-up
    // (RULE-P071, FR-P025). Tingkat penting saluran tidak bisa dinaikkan
    // lagi setelah dibuat.
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(
        ReminderChannel.sleepAffirmation.id,
        AppTexts.sleepAffirmationChannelName,
        description: AppTexts.sleepAffirmationChannelDescription,
        importance: Importance.low,
        playSound: false,
        enableVibration: false,
        showBadge: false,
      ),
    );
  }

  void _onResponse(NotificationResponse response) {
    final String? payload = response.payload;
    if (payload != null && payload.isNotEmpty) {
      _taps.add(ReminderPayload.withAction(response.actionId, payload));
    }
  }

  /// Menyelaraskan zona waktu lokal paket `timezone` dengan perangkat.
  Future<void> _syncLocalTimezone() async {
    final TimezoneInfo info = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(info.identifier));
  }

  @override
  Future<ReminderCapabilities> capabilities() async {
    await _syncLocalTimezone();
    final bool? exact = await _android?.canScheduleExactNotifications();
    return ReminderCapabilities(
      exactAlarmsAllowed: exact ?? false,
      timezoneId: tz.local.name,
    );
  }

  @override
  Future<bool> schedule(ReminderRequest request) async {
    final DateTime at = request.fireAt;
    final tz.TZDateTime when = tz.TZDateTime(
      tz.local,
      at.year,
      at.month,
      at.day,
      at.hour,
      at.minute,
    );
    // Plugin menolak waktu yang sudah lewat dengan melempar galat.
    final tz.TZDateTime earliest = tz.TZDateTime.now(tz.local)
        .add(AppConstants.reminderMinLead);
    if (!when.isAfter(earliest)) {
      return false;
    }
    final AndroidNotificationDetails details = _detailsFor(request);
    await _plugin.zonedSchedule(
      id: request.notifId,
      scheduledDate: when,
      notificationDetails: NotificationDetails(android: details),
      androidScheduleMode: request.exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      title: request.title,
      body: request.body,
      payload: request.payload,
      // Plugin menghitung bunyi pertama dari "sekarang", bukan dari
      // [when]; `ReminderPlanner` hanya mengisi `repeat` bila keduanya sama.
      matchDateTimeComponents: switch (request.repeat) {
        null => null,
        RepeatFreq.daily => DateTimeComponents.time,
        RepeatFreq.weekly => DateTimeComponents.dayOfWeekAndTime,
        RepeatFreq.monthly => DateTimeComponents.dayOfMonthAndTime,
        RepeatFreq.yearly => DateTimeComponents.dateAndTime,
      },
    );
    return true;
  }

  /// Rincian notifikasi menurut saluran. Layar kunci: `private`
  /// menyembunyikan isi di layar kunci aman (RULE-P045); plugin tidak
  /// menyediakan versi publik sendiri.
  AndroidNotificationDetails _detailsFor(ReminderRequest request) {
    final NotificationVisibility visibility = request.hideOnLockscreen
        ? NotificationVisibility.private
        : NotificationVisibility.public;
    final bool isTask = ReminderPayload.taskIdOf(request.payload) != null;
    switch (request.channel) {
      case ReminderChannel.sleep:
        return AndroidNotificationDetails(
          ReminderChannel.sleep.id,
          AppTexts.sleepChannelName,
          channelDescription: AppTexts.sleepChannelDescription,
          icon: _smallIcon,
          color: _accent,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          category: AndroidNotificationCategory.reminder,
          visibility: visibility,
        );
      case ReminderChannel.sleepAffirmation:
        return AndroidNotificationDetails(
          ReminderChannel.sleepAffirmation.id,
          AppTexts.sleepAffirmationChannelName,
          channelDescription: AppTexts.sleepAffirmationChannelDescription,
          icon: _smallIcon,
          color: _accent,
          importance: Importance.low,
          priority: Priority.low,
          playSound: false,
          enableVibration: false,
          silent: true,
          category: AndroidNotificationCategory.reminder,
          visibility: visibility,
        );
      case ReminderChannel.event:
        return AndroidNotificationDetails(
          ReminderChannel.event.id,
          AppTexts.eventChannelName,
          channelDescription: AppTexts.eventChannelDescription,
          icon: _smallIcon,
          color: _accent,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          visibility: visibility,
        );
      case ReminderChannel.deadline:
      case ReminderChannel.focus:
        // `focus` tidak lewat jalur ini (lihat `scheduleEnd`); pengingat
        // tenggat memakai rincian bawaan.
        return AndroidNotificationDetails(
          request.channel.id,
          AppTexts.reminderChannelDeadlineName,
          channelDescription: AppTexts.reminderChannelDeadlineDescription,
          icon: _smallIcon,
          color: _accent,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          visibility: visibility,
          // Hanya pengingat tugas: layar penuh saat HP terkunci (mockup 29)
          // dan tombol Selesai serta Tunda (mockup 30). Tombol membuka
          // aplikasi, jadi tidak ada proses latar belakang (OQ-P92).
          fullScreenIntent: isTask,
          actions: isTask
              ? const <AndroidNotificationAction>[
                  AndroidNotificationAction(
                    ReminderPayload.actionDone,
                    AppTexts.statusDone,
                    showsUserInterface: true,
                  ),
                  AndroidNotificationAction(
                    ReminderPayload.actionSnooze,
                    AppTexts.inboxSnooze,
                    showsUserInterface: true,
                  ),
                ]
              : null,
        );
    }
  }

  @override
  Future<bool> scheduleEnd({
    required DateTime endsAt,
    required String title,
    required String body,
    required String payload,
  }) async {
    await initialize();
    await _syncLocalTimezone();
    // Instan mutlak berpresisi detik: sesi 25 menit yang mulai pukul 10.03.40
    // berakhir 10.28.40, bukan 10.28.00 (bandingkan `schedule`).
    final tz.TZDateTime when = tz.TZDateTime.from(endsAt, tz.local);
    final tz.TZDateTime earliest = tz.TZDateTime.now(tz.local)
        .add(AppConstants.reminderMinLead);
    if (!when.isAfter(earliest)) {
      return false;
    }
    final bool exact = await _android?.canScheduleExactNotifications() ?? false;
    final AndroidNotificationDetails details = AndroidNotificationDetails(
      ReminderChannel.focus.id,
      AppTexts.focusChannelName,
      channelDescription: AppTexts.focusChannelDescription,
      icon: _smallIcon,
      color: _accent,
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
    );
    await _plugin.zonedSchedule(
      id: AppConstants.focusNotificationId,
      scheduledDate: when,
      notificationDetails: NotificationDetails(android: details),
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      title: title,
      body: body,
      payload: payload,
    );
    return true;
  }

  @override
  Future<void> cancelEnd() async {
    await initialize();
    await _plugin.cancel(id: AppConstants.focusNotificationId);
  }

  @override
  Future<void> cancel(int notifId) => _plugin.cancel(id: notifId);

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  @override
  Future<String?> takeLaunchPayload() async {
    if (_launchChecked) {
      return null;
    }
    _launchChecked = true;
    final NotificationAppLaunchDetails? details = await _plugin
        .getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) {
      return null;
    }
    final NotificationResponse? response = details.notificationResponse;
    final String? payload = response?.payload;
    return payload == null
        ? null
        : ReminderPayload.withAction(response?.actionId, payload);
  }
}
