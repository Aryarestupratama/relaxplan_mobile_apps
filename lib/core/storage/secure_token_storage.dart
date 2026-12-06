import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/storage/token_storage.dart';

/// [TokenStorage] di Keystore Android lewat `flutter_secure_storage`.
class SecureTokenStorage implements TokenStorage {
  const SecureTokenStorage({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _storage = storage;

  final FlutterSecureStorage _storage;

  /// Galat platform (misalnya Keystore rusak) dianggap "tidak ada token"
  /// agar pengguna diarahkan masuk ulang, bukan terjebak galat teknis.
  @override
  Future<String?> read() async {
    try {
      final String? value = await _storage.read(
        key: AppConstants.tokenStorageKey,
      );
      return (value == null || value.isEmpty) ? null : value;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> write(String token) {
    return _storage.write(key: AppConstants.tokenStorageKey, value: token);
  }

  @override
  Future<void> clear() {
    return _storage.delete(key: AppConstants.tokenStorageKey);
  }
}
