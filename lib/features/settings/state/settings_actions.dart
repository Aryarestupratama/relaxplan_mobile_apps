import 'package:relaxplan/features/settings/data/settings_changes.dart';
import 'package:relaxplan/features/settings/data/settings_repository.dart';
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

  Future<bool> setHideTitleOnLockscreen({required bool hide}) {
    return _guard(SettingsChanges(hideTitleOnLockscreen: hide));
  }

  /// Menolak jam di luar 0..6 (server juga menolak).
  Future<bool> setDayStartHour(int hour) async {
    if (hour < SettingsChoices.dayStartMin ||
        hour > SettingsChoices.dayStartMax) {
      return false;
    }
    return _guard(SettingsChanges(dayStartHour: hour));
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
