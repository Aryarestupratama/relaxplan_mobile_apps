/// Nama hari untuk pemilih "Hari yang dilewati"; indeks 0 adalah Senin
/// (nomor hari ISO 1).
abstract final class SplitLabels {
  static const List<String> shortDays = <String>[
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> fullDays = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  /// Lama tunggu dalam kata-kata: detik, menit, atau jam (dibulatkan ke
  /// satuan terdekat, paling sedikit 1). Dipakai untuk `Retry-After`.
  static String wait(Duration duration) {
    final int seconds = duration.inSeconds < 1 ? 1 : duration.inSeconds;
    if (seconds < 60) {
      return '$seconds detik';
    }
    final int minutes = (seconds / 60).ceil();
    if (minutes < 60) {
      return '$minutes menit';
    }
    final int hours = (minutes / 60).round();
    return '$hours jam';
  }
}
