import 'package:relaxplan/features/planner/data/applied_plan.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_draft.dart';
import 'package:relaxplan/features/planner/state/split_form_validation.dart';
import 'package:relaxplan/features/planner/state/split_preview.dart';

/// Mengapa permintaan pembagian tidak menghasilkan usulan (SCR-P17).
enum SplitFailureKind {
  /// Tidak ada koneksi.
  offline,

  /// Batas per menit (`busy`): boleh dicoba lagi oleh pengguna.
  busy,

  /// Jatah harian habis (`daily_limit`): tidak ada "Coba lagi".
  dailyLimit,

  /// Galat lain: batas waktu, server, atau jawaban tak dikenal.
  unavailable,
}

class SplitFailure {
  const SplitFailure({
    required this.kind,
    required this.message,
    this.retryAt,
    this.retryAfter,
  });

  final SplitFailureKind kind;

  /// Aman ditampilkan.
  final String message;

  /// Saat "Coba lagi" boleh dipakai lagi (`Retry-After` dari server pada
  /// `busy`); `null` bila tidak ada tunggu.
  final DateTime? retryAt;

  /// Lama tunggu yang diminta server (`Retry-After`); pada `daily_limit`
  /// sampai jatah harian kembali.
  final Duration? retryAfter;

  bool get canRetry => kind != SplitFailureKind.dailyLimit;
}

/// Keadaan alur Bagi dengan AI. Urutan tampilan: [submitting], [applied],
/// [result], [failure], lalu formulir.
class SplitState {
  const SplitState({
    required this.draft,
    this.errors = const SplitFormErrors(),
    this.submitting = false,
    this.failure,
    this.result,
    this.preview,
    this.notice,
    this.applying = false,
    this.applied,
    this.applyError,
    this.undoClosed = false,
    this.focusMinutes = false,
  });

  final SplitDraft draft;
  final SplitFormErrors errors;
  final bool submitting;
  final SplitFailure? failure;

  /// Jawaban server apa adanya.
  final SplitResult? result;

  /// Salinan [result] yang disunting pengguna; ada bersama [result].
  final SplitPreview? preview;

  /// Pesan di atas formulir untuk galat yang bukan milik satu kolom.
  final String? notice;

  /// Sedang menulis tugas ke basis data lokal (Terapkan).
  final bool applying;

  /// Ada setelah Terapkan berhasil; tugasnya sudah dibuat.
  final AppliedPlan? applied;

  /// Pesan di pratinjau bila Terapkan gagal.
  final String? applyError;

  /// "Batalkan" sudah tidak berlaku (ada tugas yang statusnya berubah,
  /// atau tugasnya sudah tidak ada).
  final bool undoClosed;

  /// Formulir dibuka dari "Tambah waktu": fokus ke "Waktu per hari".
  final bool focusMinutes;
}
