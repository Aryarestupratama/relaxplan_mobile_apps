import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/settings/data/settings_changes.dart';
import 'package:relaxplan/features/settings/data/settings_repository.dart';
import 'package:relaxplan/features/settings/state/pomodoro_values.dart';
import 'package:relaxplan/features/settings/state/settings_choices.dart';

/// Aksi pengguna atas pengaturan untuk lapisan UI. Membungkus
/// [SettingsRepository] (RULE-P022); kegagalan menjadi `false` agar layar
/// cukup menampilkan pesan umum tanpa isi galat (RULE-P040).
class SettingsActions {
  SettingsActions(this._settings);

  final SettingsRepository _settings;

  Future<bool> setReminderOffsets(Set<int> selected) {
    return _guard(
      SettingsChanges(
        reminderOffsets: SettingsChoices.serializeOffsets(selected),
      ),
    );
  }

  /// Menolak jam di luar 0..6 (server juga menolak).
  Future<bool> setDayStartHour(int hour) async {
    if (hour < SettingsChoices.dayStartMin ||
        hour > SettingsChoices.dayStartMax) {
      return false;
    }
    return _guard(SettingsChanges(dayStartHour: hour));
  }

  /// Menyimpan keempat nilai Pomodoro; menolak nilai di luar batas server.
  Future<bool> setPomodoro(PomodoroValues values) async {
    if (!values.isValid) {
      return false;
    }
    return _guard(
      SettingsChanges(
        pomodoroFocusMinutes: values.focusMinutes,
        pomodoroShortBreakMinutes: values.shortBreakMinutes,
        pomodoroLongBreakMinutes: values.longBreakMinutes,
        pomodoroCycles: values.cycles,
      ),
    );
  }

  /// Menyimpan jam tidur `HH:mm`; menolak bentuk yang salah (FR-P025).
  Future<bool> setBedtime(String bedtime) async {
    final ({int hour, int minute})? time = FloatingTime.parseTime(bedtime);
    if (time == null) {
      return false;
    }
    return _guard(
      SettingsChanges(bedtime: FloatingTime.formatTime(time.hour, time.minute)),
    );
  }

  /// Menyimpan target tidur; menolak nilai di luar 240..720 menit (server
  /// juga menolak).
  Future<bool> setSleepTargetMinutes(int minutes) async {
    if (minutes < SettingsChoices.sleepTargetMin ||
        minutes > SettingsChoices.sleepTargetMax) {
      return false;
    }
    return _guard(SettingsChanges(sleepTargetMinutes: minutes));
  }

  Future<bool> setSleepReminderEnabled({required bool enabled}) {
    return _guard(SettingsChanges(sleepReminderEnabled: enabled));
  }

  Future<bool> setMidsleepAffirmationEnabled({required bool enabled}) {
    return _guard(SettingsChanges(midsleepAffirmationEnabled: enabled));
  }

  /// Menyalakan atau mematikan dialog bentrok jam tidur (FR-P026).
  Future<bool> setSleepConflictHintEnabled({required bool enabled}) {
    return _guard(SettingsChanges(sleepConflictHintEnabled: enabled));
  }

  /// Menyimpan cara menilai prioritas (FR-P040a): `level` atau `matrix`.
  /// Nilai lain ditolak. Tidak menyentuh penilaian atau prioritas tugas.
  Future<bool> setPriorityMethod(String method) async {
    if (method != SettingsChoices.priorityLevel &&
        method != SettingsChoices.priorityMatrix) {
      return false;
    }
    return _guard(SettingsChanges(priorityMethod: method));
  }

  /// Menyimpan tema warna (FR-P036, `theme`). Hanya enam tema yang dikenal;
  /// nilai lain ditolak. Belum dipakai layar (TASK-P141).
  Future<bool> setTheme(String theme) async {
    if (!SettingsChoices.themes.contains(theme)) {
      return false;
    }
    return _guard(SettingsChanges(theme: theme));
  }

  /// Menyimpan tampilan awal tab Jadwal (`default_view`): `schedule`,
  /// `matrix`, atau `kanban`. Nilai lain ditolak (termasuk `list`, yang
  /// tidak ada lagi di sheet).
  Future<bool> setDefaultView(String view) async {
    if (view != SettingsChoices.viewSchedule &&
        view != SettingsChoices.viewMatrix &&
        view != SettingsChoices.viewKanban) {
      return false;
    }
    return _guard(SettingsChanges(defaultView: view));
  }

  Future<bool> _guard(SettingsChanges changes) async {
    try {
      await _settings.update(changes);
      return true;
    } on Object {
      return false;
    }
  }
}
