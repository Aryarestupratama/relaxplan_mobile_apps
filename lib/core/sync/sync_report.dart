import 'package:relaxplan/core/error/api_exception.dart';

/// Hasil satu putaran sinkron.
enum SyncOutcome {
  /// Antrean terkirim dan perubahan server sudah diterapkan.
  synced,

  /// Tidak ada koneksi (atau melewati batas waktu); antrean tetap.
  offline,

  /// Server meminta jeda (429); lihat [SyncReport.retryAfter].
  rateLimited,

  /// 401: sesi berakhir. `SessionController` yang menangani lewat
  /// `SessionExpiredSignal`.
  sessionEnded,

  /// Akun tidak boleh sinkron (nonaktif, belum verifikasi, tanpa izin);
  /// lihat [SyncReport.error].
  blocked,

  /// Galat lain (server, bentuk respons); antrean tetap.
  failed,
}

class SyncReport {
  const SyncReport({
    required this.outcome,
    this.pushed = 0,
    this.pulled = 0,
    this.rejected = 0,
    this.retryAfter,
    this.error,
  });

  final SyncOutcome outcome;

  /// Mutasi yang diterima server (`applied` atau `duplicate`).
  final int pushed;

  /// Baris dari server yang ditulis ke basis data lokal.
  final int pulled;

  /// Mutasi yang ditolak server dan sudah dipulihkan dari server pada putaran
  /// ini (untuk pesan ramah satu kali).
  final int rejected;

  /// Tunggu minimum sebelum mencoba lagi (hanya [SyncOutcome.rateLimited]).
  final Duration? retryAfter;

  /// Galat aman tampil (hanya [SyncOutcome.blocked]).
  final ApiException? error;

  bool get isSynced => outcome == SyncOutcome.synced;

  /// Menggabungkan putaran lanjutan: hitungan dijumlahkan, hasil terakhir
  /// yang dipakai.
  SyncReport followedBy(SyncReport next) {
    return SyncReport(
      outcome: next.outcome,
      pushed: pushed + next.pushed,
      pulled: pulled + next.pulled,
      rejected: rejected + next.rejected,
      retryAfter: next.retryAfter,
      error: next.error,
    );
  }
}
