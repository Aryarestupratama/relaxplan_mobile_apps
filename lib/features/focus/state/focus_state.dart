import 'package:relaxplan/features/focus/data/active_focus.dart';

/// Keadaan layar Fokus (SCR-P27, P28, P30).
sealed class FocusState {
  const FocusState();
}

/// Siap mulai (SCR-P27): tidak ada sesi berjalan.
final class FocusIdle extends FocusState {
  const FocusIdle();
}

/// Timer berjalan (SCR-P28). Sesi yang waktunya sudah habis saat aplikasi
/// tidak terlihat tetap berkeadaan ini sampai dicatat oleh
/// `FocusController.completeIfDue`.
final class FocusRunning extends FocusState {
  const FocusRunning(this.session);

  final ActiveFocus session;
}

/// Ringkasan sesi yang baru berakhir (SCR-P30).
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
  });

  final int plannedSeconds;
  final int actualSeconds;

  /// Waktu sesi habis (bukan dihentikan lebih awal).
  final bool completed;
  final String? taskId;
}
