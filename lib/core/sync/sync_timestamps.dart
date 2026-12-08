/// Perbandingan cap waktu sinkron (RULE-P033, RULE-P038).
abstract final class SyncTimestamps {
  /// Apakah perubahan dari server ([incoming]) boleh menimpa baris lokal
  /// ([local]): hanya bila tidak lebih lama (Architecture 5.1: terapkan bila
  /// `updated_at` lebih baru atau sama, sehingga pull berulang idempoten).
  ///
  /// Diurai sebagai waktu, bukan dibandingkan sebagai teks, karena presisi
  /// pecahan detik berbeda (klien 3 atau 6 digit, server 6 digit). Bila salah
  /// satu tidak terbaca, server dianggap benar.
  static bool incomingWins({required String? local, required String incoming}) {
    if (local == null) {
      return true;
    }
    final DateTime? localTime = DateTime.tryParse(local);
    final DateTime? incomingTime = DateTime.tryParse(incoming);
    if (localTime == null || incomingTime == null) {
      return true;
    }
    return !incomingTime.isBefore(localTime);
  }
}
