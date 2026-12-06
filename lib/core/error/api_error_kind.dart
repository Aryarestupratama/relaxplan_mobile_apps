/// Jenis galat API yang dibedakan UI dan lapisan sinkron.
enum ApiErrorKind {
  /// Tidak ada koneksi ke server.
  offline,

  /// Koneksi atau jawaban melewati batas waktu.
  timeout,

  /// 401: token tidak ada, kedaluwarsa, atau dicabut.
  unauthenticated,

  /// 403 umum.
  forbidden,

  /// 403 `consent_required`.
  consentRequired,

  /// 403 `unverified`: email belum diverifikasi.
  unverified,

  /// 403 `account_inactive`.
  accountInactive,

  /// 404.
  notFound,

  /// 422 `validation_failed`.
  validation,

  /// 413 `payload_too_large`.
  payloadTooLarge,

  /// 429 (`rate_limited`, `daily_limit`, `busy`); bedakan lewat `code`.
  rateLimited,

  /// 410 `cursor_expired`.
  cursorExpired,

  /// 503 (misalnya `ai_unavailable`).
  serviceUnavailable,

  /// 5xx lain.
  server,

  /// Respons sukses tetapi bentuknya bukan yang dijanjikan kontrak.
  invalidResponse,

  /// Selain di atas.
  unknown,
}
