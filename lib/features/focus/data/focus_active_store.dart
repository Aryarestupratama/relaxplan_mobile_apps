import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/features/focus/data/active_focus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan sesi fokus yang sedang berjalan, supaya timer bertahan
/// setelah proses mati (RULE-P075). Hanya angka, cap waktu, dan ID tugas
/// (non-sensitif), jadi boleh di `shared_preferences` (RULE-P031). Dibuang
/// saat keluar akun (Architecture 6.5).
abstract interface class FocusActiveStore {
  /// Sesi yang tersimpan; null bila tidak ada atau datanya rusak.
  ActiveFocus? read();

  Future<void> write(ActiveFocus session);

  Future<void> clear();
}

class SharedFocusActiveStore implements FocusActiveStore {
  SharedFocusActiveStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  ActiveFocus? read() {
    return ActiveFocus.decode(_prefs.getString(AppConstants.prefFocusActive));
  }

  @override
  Future<void> write(ActiveFocus session) async {
    await _prefs.setString(AppConstants.prefFocusActive, session.encode());
  }

  @override
  Future<void> clear() async {
    await _prefs.remove(AppConstants.prefFocusActive);
  }
}
