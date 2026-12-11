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
}
