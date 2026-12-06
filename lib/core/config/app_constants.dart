/// Konstanta produk (RULE-P026). Nilai yang juga dikirim server lewat
/// `GET /config` (`limits.relaxplan`) hanya dipakai sebagai nilai cadangan
/// dan diberi awalan `fallback`.
abstract final class AppConstants {
  /// Jalur API; host datang dari `--dart-define=API_BASE_URL`.
  static const String apiPath = '/api/v1';

  /// Jam awal hari tampilan (FR-P009), dapat diatur pengguna.
  static const int defaultDayStartHour = 4;

  /// Jendela penjadwalan pengingat bergulir (ADR-P06).
  static const int reminderWindowDays = 30;
  static const int maxScheduledReminders = 200;

  /// Waktu "Batalkan" setelah Terapkan (FR-P015).
  static const Duration undoWindow = Duration(seconds: 10);

  /// Batas waktu permintaan pembagian AI (API-P003).
  static const Duration splitTimeout = Duration(seconds: 20);

  // Nilai cadangan batas dari server.
  static const int fallbackTitleMaxChars = 120;
  static const int fallbackDescriptionMaxChars = 2000;
  static const int fallbackNoteMaxChars = 10000;
  static const int fallbackSplitMaxDays = 31;
  static const int fallbackSplitNoteMaxChars = 500;
  static const int fallbackSplitPerDay = 10;
  static const int fallbackSubtasksMax = 20;
  static const int fallbackAttachmentMaxBytes = 5242880;
  static const int fallbackAttachmentsPerItem = 3;
}
