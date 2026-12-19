import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/focus/state/focus_durations.dart';

SettingsRow _row({
  int focus = 25,
  int short = 5,
  int long = 15,
  int cycles = 4,
}) {
  return SettingsRow(
    id: 'me',
    bedtime: '21:00',
    sleepTargetMinutes: 480,
    sleepReminderEnabled: true,
    midsleepAffirmationEnabled: true,
    sleepConflictHintEnabled: true,
    reminderOffsets: '[]',
    hideTitleOnLockscreen: false,
    dayStartHour: 4,
    defaultView: 'list',
    priorityMethod: 'level',
    pomodoroFocusMinutes: focus,
    pomodoroShortBreakMinutes: short,
    pomodoroLongBreakMinutes: long,
    pomodoroCycles: cycles,
    theme: 'lavender',
  );
}

void main() {
  test('minutes mengikuti jenis sesi', () {
    final SettingsRow row = _row(focus: 40, short: 7, long: 20);
    expect(FocusDurations.minutes(FocusKind.focus, row), 40);
    expect(FocusDurations.minutes(FocusKind.shortBreak, row), 7);
    expect(FocusDurations.minutes(FocusKind.longBreak, row), 20);
  });

  test('nilai tak masuk akal diganti bawaan', () {
    final SettingsRow row = _row(focus: 0, short: -1, long: 0, cycles: 0);
    expect(
      FocusDurations.minutes(FocusKind.focus, row),
      AppConstants.defaultPomodoroFocusMinutes,
    );
    expect(
      FocusDurations.minutes(FocusKind.shortBreak, row),
      AppConstants.defaultPomodoroShortBreakMinutes,
    );
    expect(
      FocusDurations.minutes(FocusKind.longBreak, row),
      AppConstants.defaultPomodoroLongBreakMinutes,
    );
    expect(FocusDurations.cycles(row), AppConstants.defaultPomodoroCycles);
  });
}
