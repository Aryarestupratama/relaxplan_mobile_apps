/// Perubahan pengaturan; kolom `null` tidak diubah.
class SettingsChanges {
  const SettingsChanges({
    this.bedtime,
    this.sleepTargetMinutes,
    this.sleepReminderEnabled,
    this.midsleepAffirmationEnabled,
    this.sleepConflictHintEnabled,
    this.reminderOffsets,
    this.hideTitleOnLockscreen,
    this.dayStartHour,
    this.defaultView,
    this.priorityMethod,
    this.pomodoroFocusMinutes,
    this.pomodoroShortBreakMinutes,
    this.pomodoroLongBreakMinutes,
    this.pomodoroCycles,
    this.theme,
  });

  final String? bedtime;
  final int? sleepTargetMinutes;
  final bool? sleepReminderEnabled;
  final bool? midsleepAffirmationEnabled;
  final bool? sleepConflictHintEnabled;
  final String? reminderOffsets;
  final bool? hideTitleOnLockscreen;
  final int? dayStartHour;
  final String? defaultView;
  final String? priorityMethod;
  final int? pomodoroFocusMinutes;
  final int? pomodoroShortBreakMinutes;
  final int? pomodoroLongBreakMinutes;
  final int? pomodoroCycles;
  final String? theme;
}
