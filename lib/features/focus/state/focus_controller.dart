import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/notifications/focus_alarm_platform.dart';
import 'package:relaxplan/core/notifications/reminder_payload.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/focus/data/active_focus.dart';
import 'package:relaxplan/features/focus/data/focus_active_store.dart';
import 'package:relaxplan/features/focus/data/focus_session_draft.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/focus/state/focus_providers.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/reminders/state/reminder_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

/// Mengatur satu sesi fokus (FR-P023, ADR-P07, RULE-P075).
///
/// Sumber kebenaran adalah sesi yang tersimpan di [FocusActiveStore] (cap
/// waktu mulai + lama rencana) dan jam sistem; keadaan di memori hanya
/// turunannya, jadi controller ini boleh dibuang dan dibangun ulang
/// (autoDispose) tanpa kehilangan timer. Saat sesi dimulai dijadwalkan satu
/// notifikasi lokal akhir sesi; tidak ada foreground service. Sesi hanya
/// dicatat (`FocusSessionRepository.record`) setelah berakhir atau
/// dihentikan (OQ-P36 b).
class FocusController extends Notifier<FocusState> {
  bool _busy = false;

  @override
  FocusState build() {
    final ActiveFocus? active = ref.read(focusActiveStoreProvider).read();
    return active == null ? const FocusIdle() : FocusRunning(active);
  }

  /// Memulai sesi baru yang lamanya dari pengaturan Pomodoro; [taskId]
  /// mengikat sesi ke tugas (opsional). `false` bila sudah ada sesi
  /// berjalan atau penyimpanan gagal.
  Future<bool> start({String? taskId}) async {
    if (_busy || state is FocusRunning) {
      return false;
    }
    _busy = true;
    try {
      final SettingsRow settings = await ref
          .read(settingsRepositoryProvider)
          .read();
      final int minutes = settings.pomodoroFocusMinutes < 1
          ? AppConstants.defaultPomodoroFocusMinutes
          : settings.pomodoroFocusMinutes;
      final ActiveFocus session = ActiveFocus(
        startedAt: ref.read(clockProvider)(),
        plannedSeconds: minutes * Duration.secondsPerMinute,
        taskId: taskId,
      );
      await ref.read(focusActiveStoreProvider).write(session);
      if (!ref.mounted) {
        return true;
      }
      state = FocusRunning(session);
      await _scheduleEnd(session);
      return true;
    } on Exception {
      return false;
    } finally {
      _busy = false;
    }
  }

  /// Menghentikan sesi lebih awal dan mencatat waktu yang sudah berjalan.
  /// `false` bila tidak ada sesi atau pencatatan gagal (sesi tetap berjalan
  /// dan dapat dicoba lagi).
  Future<bool> stop() => _finish(requireDue: false);

  /// Mencatat sesi bila waktunya sudah habis; tidak berbuat apa pun bila
  /// belum. Aman dipanggil berulang.
  Future<bool> completeIfDue() => _finish(requireDue: true);

  /// Dari ringkasan kembali ke keadaan siap mulai.
  void dismissSummary() {
    if (state is FocusSummary) {
      state = const FocusIdle();
    }
  }

  Future<bool> _finish({required bool requireDue}) async {
    final FocusState current = state;
    if (_busy || current is! FocusRunning) {
      return false;
    }
    final ActiveFocus session = current.session;
    final DateTime now = ref.read(clockProvider)();
    final bool due = session.isDue(now);
    if (requireDue && !due) {
      return false;
    }
    _busy = true;
    try {
      final int actualSeconds = due
          ? session.plannedSeconds
          : session.elapsed(now).inSeconds;
      final DateTime endedAt = due ? session.endsAt : now;
      await ref
          .read(focusSessionRepositoryProvider)
          .record(
            FocusSessionDraft(
              kind: FocusKind.focus,
              plannedSeconds: session.plannedSeconds,
              actualSeconds: actualSeconds,
              startedAt: session.startedAt,
              endedAt: endedAt,
              taskId: await _existingTaskId(session.taskId),
              completed: due,
            ),
          );
      // Dicatat dulu, baru dibuang: bila proses mati di antaranya, yang
      // terjadi paling buruk satu catatan ganda, bukan sesi yang hilang.
      await ref.read(focusActiveStoreProvider).clear();
      await _cancelEnd();
      if (!ref.mounted) {
        return true;
      }
      state = FocusSummary(
        FocusResult(
          plannedSeconds: session.plannedSeconds,
          actualSeconds: actualSeconds,
          completed: due,
          taskId: session.taskId,
        ),
      );
      return true;
    } on Exception {
      return false;
    } finally {
      _busy = false;
    }
  }

  /// Tugas yang sudah dihapus selama sesi berjalan tidak diikat ke catatan,
  /// supaya server tidak menolaknya.
  Future<String?> _existingTaskId(String? taskId) async {
    if (taskId == null) {
      return null;
    }
    final Task? task = await ref
        .read(taskRepositoryProvider)
        .watchById(taskId)
        .first;
    return task == null ? null : taskId;
  }

  /// Notifikasi akhir sesi adalah tambahan; timer tetap benar di dalam
  /// aplikasi bila penjadwalan gagal (mis. izin notifikasi belum diberikan).
  Future<void> _scheduleEnd(ActiveFocus session) async {
    try {
      final FocusAlarmPlatform alarm = ref.read(focusAlarmPlatformProvider);
      await alarm.scheduleEnd(
        endsAt: session.endsAt,
        title: AppTexts.focusNotificationTitle,
        body: AppTexts.focusNotificationBody,
        payload: ReminderPayload.focus,
      );
    } on Exception {
      // Tanpa notifikasi, pengguna tetap melihat timer saat membuka aplikasi.
    }
  }

  Future<void> _cancelEnd() async {
    try {
      await ref.read(focusAlarmPlatformProvider).cancelEnd();
    } on Exception {
      // Notifikasi yang gagal dibatalkan tidak menahan pencatatan sesi.
    }
  }
}

final focusControllerProvider =
    NotifierProvider.autoDispose<FocusController, FocusState>(
      FocusController.new,
    );

/// Lama satu sesi fokus dalam menit menurut pengaturan; cadangan bawaan
/// sampai pengaturan terbaca. Dipakai layar siap mulai.
final Provider<int> focusPlannedMinutesProvider = Provider<int>((ref) {
  return ref.watch(settingsProvider).value?.pomodoroFocusMinutes ??
      AppConstants.defaultPomodoroFocusMinutes;
});
