/// Perbandingan versi aplikasi (FR-P052). Fungsi murni agar mudah diuji.
abstract final class AppVersion {
  static final RegExp _digits = RegExp(r'^\d{1,9}$');
  static final RegExp _suffixStart = RegExp(r'[+-]');
  static const int _partCount = 3;

  /// `true` hanya bila [current] jelas lebih lama dari [minimum]. Versi yang
  /// tidak bisa dibaca menghasilkan `false` (gagal-terbuka).
  static bool isOlder(String current, String minimum) {
    final List<int>? a = _parse(current);
    final List<int>? b = _parse(minimum);
    if (a == null || b == null) {
      return false;
    }
    for (int i = 0; i < _partCount; i++) {
      if (a[i] != b[i]) {
        return a[i] < b[i];
      }
    }
    return false;
  }

  /// `1`, `1.2`, atau `1.2.3`; akhiran `+build` dan `-label` diabaikan.
  static List<int>? _parse(String raw) {
    final List<String> parts = raw.trim().split(_suffixStart).first.split('.');
    if (parts.length > _partCount || !parts.every(_digits.hasMatch)) {
      return null;
    }
    return <int>[
      for (int i = 0; i < _partCount; i++)
        i < parts.length ? int.parse(parts[i]) : 0,
    ];
  }
}
