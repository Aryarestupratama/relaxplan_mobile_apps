import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/features/focus/data/active_focus.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';

/// Keadaan layar Fokus (SCR-P27, P28, P29, P30).
sealed class FocusState {
  const FocusState();
}

/// Siap mulai (SCR-P27): tidak ada sesi berjalan.
final class FocusIdle extends FocusState {
  const FocusIdle();
}

/// Timer berjalan: fokus (SCR-P28) atau istirahat (SCR-P29, lihat
/// `session.isBreak`). Sesi yang waktunya sudah habis saat aplikasi tidak
/// terlihat tetap berkeadaan ini sampai dicatat oleh
/// `FocusController.completeIfDue`.
final class FocusRunning extends FocusState {
  const FocusRunning(this.session);

  final ActiveFocus session;
}

/// Ringkasan sesi yang baru berakhir (SCR-P30), fokus maupun istirahat.
final class FocusSummary extends FocusState {
  const FocusSummary(this.result);

  final FocusResult result;
}

/// Hasil satu sesi yang sudah dicatat. Hanya angka dan ID (RULE-P040).
class FocusResult {
  const FocusResult({
    required this.plannedSeconds,
    required this.actualSeconds,
    required this.completed,
    this.taskId,
    this.kind = FocusKind.focus,
    this.cycle = 1,
    this.cycles = AppConstants.defaultPomodoroCycles,
  });

  final int plannedSeconds;
  final int actualSeconds;

  /// Waktu sesi habis (bukan dihentikan lebih awal).
  final bool completed;
  final String? taskId;

  /// Salah satu [FocusKind].
  final String kind;

  /// Urutan sesi fokus dalam siklus; istirahat membawa urutan sesi fokus
  /// yang mendahuluinya.
  final int cycle;
  final int cycles;

  bool get isBreak => kind != FocusKind.focus;

  /// Urutan sesi fokus berikutnya: kembali ke 1 setelah sesi terakhir siklus.
  int get nextCycle => cycle >= cycles ? 1 : cycle + 1;

  /// Jenis istirahat setelah sesi fokus ini: panjang setelah sesi terakhir
  /// siklus, selain itu singkat.
  String get breakKind =>
      cycle >= cycles ? FocusKind.longBreak : FocusKind.shortBreak;
}
