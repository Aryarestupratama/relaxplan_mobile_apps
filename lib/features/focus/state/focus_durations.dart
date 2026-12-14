import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';

/// Lama sesi dalam menit menurut pengaturan Pomodoro; nilai tak masuk akal
/// diganti bawaan. Dipakai controller dan layar siap mulai.
abstract final class FocusDurations {
  static int minutes(String kind, SettingsRow settings) {
    final (int value, int fallback) = switch (kind) {
      FocusKind.shortBreak => (
        settings.pomodoroShortBreakMinutes,
        AppConstants.defaultPomodoroShortBreakMinutes,
      ),
      FocusKind.longBreak => (
        settings.pomodoroLongBreakMinutes,
        AppConstants.defaultPomodoroLongBreakMinutes,
      ),
      _ => (
        settings.pomodoroFocusMinutes,
        AppConstants.defaultPomodoroFocusMinutes,
      ),
    };
    return value < 1 ? fallback : value;
  }

  /// Sesi per siklus; nilai tak masuk akal diganti bawaan.
  static int cycles(SettingsRow settings) => settings.pomodoroCycles < 1
      ? AppConstants.defaultPomodoroCycles
      : settings.pomodoroCycles;
}
