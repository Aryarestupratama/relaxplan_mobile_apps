import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/features/auth/data/profile_storage.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';

/// [ProfileStorage] di Keystore Android lewat `flutter_secure_storage`
/// (nama dan email adalah data pribadi, jadi tidak di `shared_preferences`).
class SecureProfileStorage implements ProfileStorage {
  const SecureProfileStorage({this._storage = const FlutterSecureStorage()});

  final FlutterSecureStorage _storage;

  /// Galat platform dianggap "tidak ada ringkasan"; pemanggil meminta
  /// pengguna masuk ulang, bukan menampilkan galat teknis.
  @override
  Future<SessionProfile?> read() async {
    try {
      final String? raw = await _storage.read(
        key: AppConstants.profileStorageKey,
      );
      if (raw == null || raw.isEmpty) {
        return null;
      }
      return SessionProfile.tryParseStored(raw);
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> write(SessionProfile profile) {
    return _storage.write(
      key: AppConstants.profileStorageKey,
      value: profile.toStorageJson(),
    );
  }

  @override
  Future<void> clear() {
    return _storage.delete(key: AppConstants.profileStorageKey);
  }
}
