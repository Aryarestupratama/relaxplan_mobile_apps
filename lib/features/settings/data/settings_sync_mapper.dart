import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/db/app_database.dart';

/// Bentuk `data` mutasi `settings` (ENT-P05, kolom Fase 1 sampai 4 dan tema).
JsonMap settingsSyncData(SettingsRow row) {
  return <String, Object?>{
    'bedtime': row.bedtime,
    'sleep_target_minutes': row.sleepTargetMinutes,
    'sleep_reminder_enabled': row.sleepReminderEnabled,
    'midsleep_affirmation_enabled': row.midsleepAffirmationEnabled,
    'sleep_conflict_hint_enabled': row.sleepConflictHintEnabled,
    'reminder_offsets': row.reminderOffsets,
    'hide_title_on_lockscreen': row.hideTitleOnLockscreen,
    'day_start_hour': row.dayStartHour,
    'default_view': row.defaultView,
    'priority_method': row.priorityMethod,
    'pomodoro_focus_minutes': row.pomodoroFocusMinutes,
    'pomodoro_short_break_minutes': row.pomodoroShortBreakMinutes,
    'pomodoro_long_break_minutes': row.pomodoroLongBreakMinutes,
    'pomodoro_cycles': row.pomodoroCycles,
    'theme': row.theme,
    'client_updated_at': row.updatedAt,
  };
}
