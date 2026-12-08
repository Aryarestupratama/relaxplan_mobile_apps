/// Membagi antrean menjadi paket kirim (API-P002).
///
/// Logika murni tanpa ketergantungan, supaya mudah diuji.
abstract final class SyncBatcher {
  /// Banyaknya mutasi dari awal [sizes] (ukuran tiap mutasi dalam byte) yang
  /// muat dalam satu paket: paling banyak [maxCount] dan total paling banyak
  /// [maxBytes]. Selalu minimal 1 bila [sizes] tidak kosong, sehingga satu
  /// mutasi yang sangat besar tetap dikirim sendirian (server yang menolak).
  static int takeCount(
    List<int> sizes, {
    required int maxCount,
    required int maxBytes,
  }) {
    if (sizes.isEmpty) {
      return 0;
    }
    int count = 0;
    int total = 0;
    for (final int size in sizes) {
      if (count >= maxCount) {
        break;
      }
      if (count > 0 && total + size > maxBytes) {
        break;
      }
      total += size;
      count++;
    }
    return count;
  }
}
