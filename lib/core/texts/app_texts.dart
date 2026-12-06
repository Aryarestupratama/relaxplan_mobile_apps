/// Bank teks antarmuka (bahasa Indonesia; RULE-P025, RULE-P054).
abstract final class AppTexts {
  static const String appName = 'Relaxplan';
  static const String devBadge = 'Mode pengembangan';
  static const String startupPlaceholder =
      'Fondasi aplikasi siap. Fitur akan menyusul.';
  static const String configErrorTitle = 'Aplikasi belum bisa dibuka';
  static const String configErrorBody =
      'Pengaturan alamat server tidak valid. '
      'Coba pasang versi terbaru atau hubungi pengembang.';

  static const String retry = 'Coba lagi';

  // Galat jaringan dan API (pesan ramah, tanpa detail teknis; RULE-P039).
  static const String errorOffline =
      'Belum bisa tersambung. Periksa internetmu, ya.';
  static const String errorTimeout =
      'Server terlalu lama menjawab. Coba lagi sebentar lagi.';
  static const String errorUnauthenticated =
      'Sesimu sudah berakhir. Silakan masuk lagi.';
  static const String errorForbidden = 'Kamu belum bisa mengakses ini.';
  static const String errorNotFound = 'Yang kamu cari tidak ditemukan.';
  static const String errorValidation = 'Periksa lagi isianmu, ya.';
  static const String errorRateLimited =
      'Terlalu banyak percobaan. Coba lagi sebentar lagi.';
  static const String errorServiceUnavailable =
      'Layanan belum tersedia. Coba lagi nanti.';
  static const String errorServer =
      'Server sedang bermasalah. Coba lagi nanti.';
  static const String errorGeneric = 'Ada yang belum berjalan. Coba lagi, ya.';

  // Pratinjau desain (hanya flavor dev; dihapus saat Beranda dibangun).
  static const String previewTitle = 'Pratinjau desain';
  static const String previewPrimary = 'Utama';
  static const String previewSecondary = 'Sekunder';
  static const String previewGhost = 'Teks';
  static const String previewCardBody = 'Kartu dengan bayangan lembut.';
  static const String previewErrorMessage =
      'Belum bisa memuat. Datamu tetap aman di perangkat.';
  static const String previewEmptyTitle = 'Belum ada tugas';
  static const String previewEmptyMessage =
      'Tambahkan tugas pertamamu, pelan-pelan saja.';
  static const String previewEmptyAction = 'Tambah tugas';
  static const String previewShowSnack = 'Tampilkan Snack';
  static const String previewSnackMessage = 'Tersimpan di perangkatmu.';
}
