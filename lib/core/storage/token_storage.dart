/// Penyimpanan token autentikasi (RULE-P031).
///
/// Token hanya boleh disimpan lewat antarmuka ini.
abstract interface class TokenStorage {
  /// Token tersimpan, atau `null` bila belum ada atau tidak terbaca.
  Future<String?> read();

  Future<void> write(String token);

  Future<void> clear();
}
