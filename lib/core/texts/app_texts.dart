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
