import 'package:relaxplan/features/settings/state/settings_choices.dart';

/// Empat nilai Pomodoro (FR-P023): menit fokus, menit istirahat singkat dan
/// panjang, serta jumlah sesi fokus per siklus.
class PomodoroValues {
  const PomodoroValues({
    required this.focusMinutes,
    required this.shortBreakMinutes,
    required this.longBreakMinutes,
    required this.cycles,
  });

  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int cycles;

  /// Semua nilai berada dalam batas yang diterima server.
  bool get isValid =>
      focusMinutes >= SettingsChoices.focusMin &&
      focusMinutes <= SettingsChoices.focusMax &&
      shortBreakMinutes >= SettingsChoices.shortBreakMin &&
      shortBreakMinutes <= SettingsChoices.shortBreakMax &&
      longBreakMinutes >= SettingsChoices.longBreakMin &&
      longBreakMinutes <= SettingsChoices.longBreakMax &&
      cycles >= SettingsChoices.cyclesMin &&
      cycles <= SettingsChoices.cyclesMax;

  @override
  bool operator ==(Object other) =>
      other is PomodoroValues &&
      other.focusMinutes == focusMinutes &&
      other.shortBreakMinutes == shortBreakMinutes &&
      other.longBreakMinutes == longBreakMinutes &&
      other.cycles == cycles;

  @override
  int get hashCode =>
      Object.hash(focusMinutes, shortBreakMinutes, longBreakMinutes, cycles);
}
