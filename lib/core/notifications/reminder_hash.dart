/// Hash deterministik (FNV-1a 32 bit) untuk ID notifikasi dan sidik jari
/// isi pengingat. `String.hashCode` tidak dijamin sama antar proses, jadi
/// tidak dipakai di sini.
abstract final class ReminderHash {
  static const int _prime = 0x01000193;
  static const int _basisA = 0x811C9DC5;
  static const int _basisB = 0x9747B28C;
  static const int _mask32 = 0xFFFFFFFF;

  /// Batas ID notifikasi Android: bilangan bulat 32 bit bertanda; dipakai
  /// hanya rentang tak negatif.
  static const int maxNotificationId = 0x7FFFFFFF;

  static int _fnv(String text, int basis) {
    int hash = basis;
    for (final int unit in text.codeUnits) {
      hash ^= unit;
      hash = (hash * _prime) & _mask32;
    }
    return hash;
  }

  /// ID notifikasi awal untuk [key]; tabrakan diselesaikan pemanggil dengan
  /// menambah 1 (lihat [nextNotificationId]).
  static int notificationId(String key) {
    return _fnv(key, _basisA) & maxNotificationId;
  }

  static int nextNotificationId(int id) => (id + 1) & maxNotificationId;

  /// Sidik jari 16 karakter heksadesimal dari [text] (dua lintasan dengan
  /// basis berbeda).
  static String fingerprint(String text) {
    return _hex(_fnv(text, _basisA)) + _hex(_fnv(text, _basisB));
  }

  static String _hex(int value) => value.toRadixString(16).padLeft(8, '0');
}
