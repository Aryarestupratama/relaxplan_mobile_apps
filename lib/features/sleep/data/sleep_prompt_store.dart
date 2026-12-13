import 'package:relaxplan/core/config/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ingatan tugas mana yang sudah pernah ditanya dialog bentrok jam tidur,
/// supaya dialog tampil sekali per tugas (FR-P026). Hanya ID tugas
/// (non-sensitif), jadi boleh di `shared_preferences` (RULE-P031). Lokal
/// per perangkat dan dibuang saat keluar akun (Architecture 6.5).
abstract interface class SleepPromptStore {
  bool wasPrompted(String taskId);

  Future<void> markPrompted(String taskId);

  Future<void> clear();
}

class SharedSleepPromptStore implements SleepPromptStore {
  SharedSleepPromptStore(this._prefs);

  final SharedPreferences _prefs;

  List<String> _ids() =>
      _prefs.getStringList(AppConstants.prefSleepPrompted) ?? <String>[];

  @override
  bool wasPrompted(String taskId) => _ids().contains(taskId);

  @override
  Future<void> markPrompted(String taskId) async {
    final List<String> ids = _ids();
    if (ids.contains(taskId)) {
      return;
    }
    ids.add(taskId);
    // Daftar tidak boleh tumbuh tanpa batas: buang yang paling lama.
    final int extra = ids.length - AppConstants.sleepPromptedMax;
    final List<String> kept = extra > 0 ? ids.sublist(extra) : ids;
    await _prefs.setStringList(AppConstants.prefSleepPrompted, kept);
  }

  @override
  Future<void> clear() async {
    await _prefs.remove(AppConstants.prefSleepPrompted);
  }
}
