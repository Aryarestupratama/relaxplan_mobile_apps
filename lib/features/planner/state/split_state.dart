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
  const SplitFailure({required this.kind, required this.message});

  final SplitFailureKind kind;

  /// Aman ditampilkan.
  final String message;

  bool get canRetry => kind != SplitFailureKind.dailyLimit;
}

/// Keadaan alur Bagi dengan AI. Urutan tampilan: [submitting], [result],
/// [failure], lalu formulir.
class SplitState {
  const SplitState({
    required this.draft,
    this.errors = const SplitFormErrors(),
    this.submitting = false,
    this.failure,
    this.result,
    this.preview,
    this.notice,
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
}
