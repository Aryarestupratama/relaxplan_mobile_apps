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
import 'package:relaxplan/features/focus/state/focus_durations.dart';
import 'package:relaxplan/features/focus/state/focus_providers.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/reminders/state/reminder_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

/// Mengatur satu sesi fokus atau istirahat (FR-P023, FR-P024, ADR-P07,
/// RULE-P075).
///
/// Sumber kebenaran adalah sesi yang tersimpan di [FocusActiveStore] (cap
/// waktu mulai + lama rencana) dan jam sistem; keadaan di memori hanya
/// turunannya, jadi controller ini boleh dibuang dan dibangun ulang
/// (autoDispose) tanpa kehilangan timer. Saat sesi dimulai dijadwalkan satu
/// notifikasi lokal akhir sesi; tidak ada foreground service. Sesi hanya
/// dicatat (`FocusSessionRepository.record`) setelah berakhir atau
/// dihentikan (OQ-P36 b).
///
/// Siklus: fokus ke-1 sampai ke-N (`pomodoro_cycles`), tiap fokus diikuti
/// istirahat singkat dan fokus terakhir diikuti istirahat panjang; sesudah
/// istirahat panjang urutan kembali ke 1. Semuanya tawaran: tidak ada yang
/// dipaksa dan siklus tidak pernah menghalangi pengguna.
class FocusController extends Notifier<FocusState> {
  bool _busy = false;

  @override
  FocusState build() {
    final ActiveFocus? active = ref.read(focusActiveStoreProvider).read();
    return active == null ? const FocusIdle() : FocusRunning(active);
  }

  /// Memulai sesi dengan lama dari pengaturan Pomodoro: fokus pertama
  /// siklus (bawaan) atau, dari layar siap mulai, istirahat singkat atau
  /// panjang ([kind], mockup 17). [extraMinutes] menambah lama sesi ini saja
  /// (bukan pengaturan), dibatasi [AppConstants.focusExtraMaxMinutes];
  /// [taskId] mengikat sesi fokus ke tugas (opsional, diabaikan untuk
  /// istirahat). `false` bila sudah ada sesi berjalan atau penyimpanan
  /// gagal.
  Future<bool> start({
    String? taskId,
    String kind = FocusKind.focus,
    int extraMinutes = 0,
  }) => _begin(
    kind: kind,
    taskId: kind == FocusKind.focus ? taskId : null,
    extraSeconds:
        extraMinutes.clamp(0, AppConstants.focusExtraMaxMinutes).toInt() *
        Duration.secondsPerMinute,
  );

  /// Dari ringkasan sesi fokus ke istirahat (singkat, atau panjang setelah
  /// sesi terakhir siklus).
  Future<bool> startBreak() {
    final FocusState current = state;
    if (current is! FocusSummary || current.result.isBreak) {
      return Future<bool>.value(false);
    }
    final FocusResult result = current.result;
    return _begin(
      kind: result.breakKind,
      taskId: result.taskId,
      cycle: result.cycle,
    );
  }

  /// Memulai sesi fokus berikutnya dari ringkasan, atau dari istirahat yang
  /// sedang berjalan (istirahat dicatat dulu menurut waktu yang sudah
  /// berjalan). Tugas ikut terbawa.
  Future<bool> continueFocus() async {
    FocusState current = state;
    if (current is FocusRunning && current.session.isBreak) {
      if (!await _finish(requireDue: false)) {
        return false;
      }
      current = state;
    }
    if (current is! FocusSummary) {
      return false;
    }
    final FocusResult result = current.result;
    return _begin(
      kind: FocusKind.focus,
      taskId: result.taskId,
      cycle: result.nextCycle,
    );
  }

  /// Menambah [AppConstants.breakExtendSeconds] pada istirahat yang sedang
  /// berjalan dan menjadwalkan ulang notifikasi akhirnya. `false` bila tidak
  /// ada istirahat berjalan atau waktunya sudah habis (layar akan mencatat
  /// dan menampilkan ringkasan).
  Future<bool> extendBreak() async {
    final FocusState current = state;
    if (_busy || current is! FocusRunning || !current.session.isBreak) {
      return false;
    }
    if (current.session.isDue(ref.read(clockProvider)())) {
      return false;
    }
    _busy = true;
    try {
      final ActiveFocus extended = current.session.extendedBy(
        AppConstants.breakExtendSeconds,
      );
      await ref.read(focusActiveStoreProvider).write(extended);
      if (!ref.mounted) {
        return true;
      }
      state = FocusRunning(extended);
      await _scheduleEnd(extended);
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

  Future<bool> _begin({
    required String kind,
    required String? taskId,
    int? cycle,
    int extraSeconds = 0,
  }) async {
    if (_busy || state is FocusRunning) {
      return false;
    }
    _busy = true;
    try {
      final SettingsRow settings = await ref
          .read(settingsRepositoryProvider)
          .read();
      final int cycles = FocusDurations.cycles(settings);
      final ActiveFocus session = ActiveFocus(
        startedAt: ref.read(clockProvider)(),
        plannedSeconds:
            FocusDurations.minutes(kind, settings) * Duration.secondsPerMinute +
            extraSeconds,
        taskId: taskId,
        kind: kind,
        // Istirahat yang dimulai dari layar siap mulai dianggap menyusul
        // sesi fokus: panjang = akhir siklus, singkat = sesi pertama.
        cycle: cycle ?? (kind == FocusKind.longBreak ? cycles : 1),
        cycles: cycles,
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
              kind: session.kind,
              plannedSeconds: session.plannedSeconds,
              actualSeconds: actualSeconds,
              startedAt: session.startedAt,
              endedAt: endedAt,
              // Istirahat bukan kerja pada tugas.
              taskId: session.isBreak
                  ? null
                  : await _existingTaskId(session.taskId),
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
          kind: session.kind,
          cycle: session.cycle,
          cycles: session.cycles,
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
      final SettingsRow settings = await ref
          .read(settingsRepositoryProvider)
          .read();
      // Jeda yang menyusul sesi fokus ini: panjang di akhir siklus.
      final int breakMinutes = FocusDurations.minutes(
        session.cycle >= session.cycles
            ? FocusKind.longBreak
            : FocusKind.shortBreak,
        settings,
      );
      await alarm.scheduleEnd(
        endsAt: session.endsAt,
        title: session.isBreak
            ? AppTexts.focusBreakNotificationTitle
            : AppTexts.focusNotificationTitle,
        body: session.isBreak
            ? AppTexts.focusBreakNotificationBody
            : AppTexts.focusNotificationBody(breakMinutes),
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
