/// Pembatas tipis ke plugin notifikasi untuk satu notifikasi akhir sesi
/// fokus (Architecture 6.4, ADR-P07). Terpisah dari `ReminderPlatform`
/// karena waktunya instan mutlak berpresisi detik (bukan waktu dinding
/// mengambang yang dibulatkan ke menit) dan tidak dicatat di
/// `scheduled_reminders`. Satu-satunya implementasi produksi:
/// `LocalNotificationsPlatform`.
abstract interface class FocusAlarmPlatform {
  /// Menjadwalkan satu notifikasi pada [endsAt], menggantikan yang lama.
  /// `false` bila waktunya sudah (hampir) lewat sehingga tidak dijadwalkan.
  /// Tidak pernah meminta izin (RULE-P041, RULE-P074).
  ///
  /// [title] dan [body] tidak boleh memuat judul tugas; [payload] hanya
  /// berisi ID atau penanda (RULE-P045).
  Future<bool> scheduleEnd({
    required DateTime endsAt,
    required String title,
    required String body,
    required String payload,
  });

  /// Membatalkan notifikasi akhir sesi, baik yang terjadwal maupun yang
  /// sudah tampil.
  Future<void> cancelEnd();
}
