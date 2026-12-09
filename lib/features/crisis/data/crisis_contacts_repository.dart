import 'package:relaxplan/core/api/api_client.dart';
import 'package:relaxplan/core/api/json_map.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/features/crisis/data/crisis_contact_list.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kontak bantuan (FR-P050): dibaca dari salinan di perangkat, atau aset
/// bawaan bila belum ada, sehingga selalu tampil tanpa internet. Salinan
/// diperbarui dari server (API-M011). Tidak berisi data pengguna, jadi
/// boleh di `shared_preferences` (RULE-P031) dan tidak dihapus saat keluar.
class CrisisContactsRepository {
  CrisisContactsRepository({
    required this._api,
    required this._preferences,
    required this._loadAsset,
  });

  final ApiClient _api;
  final SharedPreferences _preferences;
  final Future<String> Function(String path) _loadAsset;

  /// Salinan tersimpan yang sah, atau daftar bawaan aplikasi.
  Future<CrisisContactList> readLocal() async {
    final String? cached = _preferences.getString(
      AppConstants.prefCrisisContacts,
    );
    if (cached != null) {
      final CrisisContactList? list = CrisisContactList.tryDecode(cached);
      if (list != null) {
        return list;
      }
    }
    final CrisisContactList? fallback = CrisisContactList.tryDecode(
      await _loadAsset(AppConstants.crisisFallbackAsset),
    );
    if (fallback == null) {
      throw StateError('Daftar kontak bantuan bawaan tidak sah.');
    }
    return fallback;
  }

  /// Mengambil daftar dari server. `true` bila salinan lokal berubah. Gagal
  /// (offline, galat server, daftar kosong) membiarkan salinan lama.
  Future<bool> refresh() async {
    final JsonMap data;
    try {
      data = await _api.get('/crisis-contacts');
    } on ApiException {
      return false;
    }
    final CrisisContactList? list = CrisisContactList.tryParse(data);
    if (list == null) {
      return false;
    }
    final String encoded = list.encode();
    if (encoded == _preferences.getString(AppConstants.prefCrisisContacts)) {
      return false;
    }
    return _preferences.setString(AppConstants.prefCrisisContacts, encoded);
  }
}
