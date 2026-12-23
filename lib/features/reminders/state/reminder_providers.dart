import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/notifications/focus_alarm_platform.dart';
import 'package:relaxplan/core/notifications/local_notifications_platform.dart';
import 'package:relaxplan/core/notifications/planned_reminder.dart';
import 'package:relaxplan/core/notifications/reminder_plan_input.dart';
import 'package:relaxplan/core/notifications/reminder_platform.dart';
import 'package:relaxplan/core/notifications/reminder_refresh_gate.dart';
import 'package:relaxplan/core/notifications/reminder_scheduler.dart';
import 'package:relaxplan/core/notifications/reminder_store.dart';
import 'package:relaxplan/core/notifications/scheduled_reminder_repository.dart';
import 'package:relaxplan/core/notifications/sleep_reminder_planner.dart';
import 'package:relaxplan/features/events/state/event_reminder_providers.dart';
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

/// Satu-satunya instance plugin notifikasi, dibagi oleh pengingat dan alarm
/// akhir sesi fokus (satu aliran ketukan, satu inisialisasi).
final Provider<LocalNotificationsPlatform> localNotificationsPlatformProvider =
    Provider<LocalNotificationsPlatform>((ref) => LocalNotificationsPlatform());

/// Pembatas ke plugin notifikasi. Di-override pada pengujian.
final Provider<ReminderPlatform> reminderPlatformProvider =
    Provider<ReminderPlatform>(
      (ref) => ref.watch(localNotificationsPlatformProvider),
    );

/// Alarm akhir sesi fokus (TASK-P075). Di-override pada pengujian.
final Provider<FocusAlarmPlatform> focusAlarmPlatformProvider =
    Provider<FocusAlarmPlatform>(
      (ref) => ref.watch(localNotificationsPlatformProvider),
    );

final Provider<ReminderStore> reminderStoreProvider = Provider<ReminderStore>(
  (ref) => ScheduledReminderRepository(ref.watch(appDatabaseProvider)),
);

/// Penjadwal pengingat tunggal (RULE-P070).
final Provider<ReminderScheduler> reminderSchedulerProvider =
    Provider<ReminderScheduler>((ref) {
      return ReminderScheduler(
        platform: ref.watch(reminderPlatformProvider),
        store: ref.watch(reminderStoreProvider),
        inbox: ref.watch(inboxRepositoryProvider),
        refreshGate: const ChannelReminderRefreshGate(),
        clock: ref.watch(clockProvider),
        loadInput: () async {
          final List<Task> tasks = await ref
              .read(taskRepositoryProvider)
              .listOpenWithDueDate();
          final SettingsRow settings = await ref
              .read(settingsRepositoryProvider)
              .read();
          final List<EventReminder> events = await ref
              .read(eventReminderRepositoryProvider)
              .listAll();
          return ReminderPlanInput(
            events: <ReminderEvent>[
              for (final EventReminder event in events)
                ReminderEvent(
                  id: event.id,
                  title: event.title,
                  startsOn: event.startsOn,
                  startsAt: event.startsAt,
                  reminderOffsets: event.reminderOffsets,
                  repeatRule: event.repeatRule,
                ),
            ],
            tasks: <ReminderTask>[
              for (final Task task in tasks)
                if (task.dueDate case final String dueDate)
                  ReminderTask(
                    id: task.id,
                    title: task.title,
                    dueDate: dueDate,
                    dueTime: task.dueTime,
                    reminderOffsets: task.reminderOffsets,
                  ),
            ],
            reminderOffsets: settings.reminderOffsets,
            // Judul selalu tampil (OQ-P11); kolom lama tidak lagi dibaca.
            hideTitleOnLockscreen: false,
            sleep: SleepPlan(
              bedtime: settings.bedtime,
              targetMinutes: settings.sleepTargetMinutes,
              bedtimeEnabled: settings.sleepReminderEnabled,
              affirmationEnabled: settings.midsleepAffirmationEnabled,
            ),
          );
        },
      );
    });
