import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/consent/state/ai_consent_controller.dart';
import 'package:relaxplan/features/planner/data/applied_plan.dart';
import 'package:relaxplan/features/planner/data/plan_draft.dart';
import 'package:relaxplan/features/planner/data/plan_repository.dart';
import 'package:relaxplan/features/planner/data/planner_repository.dart';
import 'package:relaxplan/features/planner/data/split_limits.dart';
import 'package:relaxplan/features/planner/data/split_request.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/data/study_period.dart';
import 'package:relaxplan/features/planner/state/plan_draft_builder.dart';
import 'package:relaxplan/features/planner/state/split_draft.dart';
import 'package:relaxplan/features/planner/state/split_form_validation.dart';
import 'package:relaxplan/features/planner/state/split_minutes_suggestion.dart';
import 'package:relaxplan/features/planner/state/split_prefill.dart';
import 'package:relaxplan/features/planner/state/split_preview.dart';
import 'package:relaxplan/features/planner/state/split_state.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';

final Provider<PlannerRepository> plannerRepositoryProvider =
    Provider<PlannerRepository>(
      (ref) => PlannerRepository(ref.watch(apiClientProvider)),
    );

/// Terapkan dan Batalkan: satu transaksi Drift ke tugas, rencana, dan
/// `outbox` (RULE-P034).
final Provider<PlanRepository> planRepositoryProvider =
    Provider<PlanRepository>(
      (ref) => PlanRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(outboxProvider),
        newId: ref.watch(idGeneratorProvider),
        clock: ref.watch(clockProvider),
      ),
    );

/// Batas isian dari server; gagal membacanya tidak menghalangi formulir.
final FutureProvider<SplitLimits> splitLimitsProvider =
    FutureProvider.autoDispose<SplitLimits>((ref) async {
      try {
        return await ref.watch(plannerRepositoryProvider).fetchLimits();
      } on ApiException {
        return SplitLimits.fallback;
      }
    });

final splitControllerProvider = NotifierProvider.autoDispose
    .family<SplitController, SplitState, SplitPrefill>(SplitController.new);

/// Mengelola isian, pengiriman, dan hasil Bagi dengan AI. Tanpa percobaan
/// ulang otomatis (RULE-P044) dan tanpa log isi (RULE-P040).
class SplitController extends Notifier<SplitState> {
  SplitController(this.prefill);

  final SplitPrefill prefill;

  /// Nomor permintaan terakhir. Hasil permintaan yang nomornya sudah
  /// tertinggal (dibatalkan pengguna) dibuang, tanpa mengubah tampilan.
  int _submitAttempt = 0;

  @override
  SplitState build() {
    // `read`, bukan `watch`: isian tidak boleh terulang dari awal.
    final String today = _today();
    final String? deadline = prefill.deadline;
    final String? validDeadline =
        deadline != null && deadline.compareTo(today) >= 0 ? deadline : null;
    final int? suggested = SplitMinutesSuggestion.suggest(
      estimateMinutes: prefill.estimateMinutes,
      startDate: today,
      deadline: validDeadline,
      skipWeekdays: const <int>{},
      today: today,
    );
    return SplitState(
      draft: SplitDraft(
        title: prefill.title,
        categoryId: prefill.categoryId,
        startDate: today,
        // Bawaan Pagi seperti mockup 13; pengguna boleh melepasnya (OQ-P80).
        preferredPeriod: StudyPeriod.morning,
        deadline: validDeadline,
        // Usulan dari estimasi (FR-P012a); tanpa usulan, bawaan stepper.
        minutes: suggested ?? AppConstants.splitMinutesDefault,
        estimateMinutes: prefill.estimateMinutes,
      ),
    );
  }

  /// Menyimpan perubahan isian. Galat lama tetap tampil sampai dikirim lagi.
  /// Bila tugas punya estimasi, waktu per hari dihitung ulang saat tanggal
  /// mulai, tenggat, atau hari dilewati berubah, sampai pengguna mengubah
  /// waktu per hari sendiri (FR-P012a).
  void edit(SplitDraft draft) {
    state = SplitState(
      draft: _withSuggestion(state.draft, draft),
      errors: state.errors,
      notice: state.notice,
    );
  }

  /// Keadaan estimasi untuk keterangan di formulir; `null` tanpa estimasi.
  SplitEstimateStatus? estimateStatus() =>
      SplitMinutesSuggestion.statusOf(state.draft, today: _today());

  /// "Kembalikan ke saran" dan "Pakai ...": waktu per hari kembali ke usulan
  /// dari estimasi dan dihitung ulang lagi saat tanggal berubah (FR-P012a).
  void useSuggestedMinutes() {
    final int? suggested = estimateStatus()?.suggestedMinutes;
    if (suggested == null || state.submitting) {
      return;
    }
    state = SplitState(
      draft: state.draft.copyWith(minutes: suggested, minutesEdited: false),
      errors: state.errors,
      notice: state.notice,
    );
  }

  SplitDraft _withSuggestion(SplitDraft before, SplitDraft after) {
    if (after.minutesEdited) {
      return after;
    }
    if (after.minutes != before.minutes) {
      return after.copyWith(minutesEdited: true);
    }
    if (after.estimateMinutes == null) {
      return after;
    }
    final bool changed =
        after.estimateMinutes != before.estimateMinutes ||
        after.startDate != before.startDate ||
        after.deadline != before.deadline ||
        !_sameDays(after.skipWeekdays, before.skipWeekdays);
    if (!changed) {
      return after;
    }
    final int? suggested = SplitMinutesSuggestion.suggest(
      estimateMinutes: after.estimateMinutes,
      startDate: after.startDate,
      deadline: after.deadline,
      skipWeekdays: after.skipWeekdays,
      today: _today(),
    );
    return suggested == null ? after : after.copyWith(minutes: suggested);
  }

  static bool _sameDays(Set<int> a, Set<int> b) =>
      a.length == b.length && a.containsAll(b);

  /// Kembali ke formulir dengan isian utuh.
  void backToForm({bool focusMinutes = false}) {
    if (!state.submitting && !state.applying && state.applied == null) {
      state = SplitState(draft: state.draft, focusMinutes: focusMinutes);
    }
  }

  /// "Batal" saat menunggu usulan (SCR-P14): kembali ke formulir dengan
  /// isian utuh. Permintaan yang sudah terkirim tidak dihentikan di
  /// jaringan; jawabannya, sukses maupun galat, dibuang saat tiba.
  void cancel() {
    if (!state.submitting) {
      return;
    }
    _submitAttempt++;
    state = SplitState(draft: state.draft);
  }

  /// Suntingan pratinjau (FR-P014). Hanya mengubah salinan di memori; tidak
  /// ada tugas yang dibuat dan tidak ada yang ditulis ke Drift atau `outbox`
  /// (RULE-P081).
  void stepPortion(int index, int delta) =>
      _editPreview((SplitPreview p) => p.stepPortion(index, delta));

  void setStart(int index, String start) =>
      _editPreview((SplitPreview p) => p.setStart(index, start));

  void setEnd(int index, String end) =>
      _editPreview((SplitPreview p) => p.setEnd(index, end));

  void moveDay(int index, String date) =>
      _editPreview((SplitPreview p) => p.moveDay(index, date));

  void removeDay(int index) =>
      _editPreview((SplitPreview p) => p.removeDay(index));

  void evenOut() => _editPreview((SplitPreview p) => p.evenOut());

  /// Tanggal yang boleh dipilih saat memindahkan hari [index]: dari hari
  /// ini (atau tanggal mulai bila lebih akhir) sampai tenggat.
  Set<String> openDatesFor(int index) {
    final SplitPreview? preview = state.preview;
    final String? deadline = state.draft.deadline;
    if (preview == null || deadline == null) {
      return <String>{};
    }
    final String today = _today();
    final String start = state.draft.startDate.compareTo(today) > 0
        ? state.draft.startDate
        : today;
    return preview.openDates(
      index: index,
      from: start,
      to: deadline,
      skipWeekdays: state.draft.skipWeekdays,
    );
  }

  void _editPreview(SplitPreview Function(SplitPreview) change) {
    final SplitPreview? preview = state.preview;
    if (preview == null ||
        state.submitting ||
        state.applying ||
        state.applied != null) {
      return;
    }
    state = SplitState(
      draft: state.draft,
      result: state.result,
      preview: change(preview),
    );
  }

  /// Terapkan (FR-P015, RULE-P081): hanya aksi ini yang membuat tugas.
  /// Satu transaksi lokal membuat rencana dan semua tugasnya sekaligus;
  /// tidak ada jaringan yang ditunggu (RULE-P034). Hanya berjalan bila
  /// total porsi 100%. Gagal: pesan di pratinjau, pilihan pengguna utuh.
  Future<void> apply() async {
    final SplitResult? result = state.result;
    final SplitPreview? preview = state.preview;
    if (result == null ||
        preview == null ||
        state.submitting ||
        state.applying ||
        state.applied != null ||
        !preview.isBalanced) {
      return;
    }
    final SplitDraft draft = state.draft;
    state = SplitState(
      draft: draft,
      result: result,
      preview: preview,
      applying: true,
    );

    SplitState next;
    try {
      final SplitLimits limits =
          ref.read(splitLimitsProvider).value ?? SplitLimits.fallback;
      final PlanDraft plan = PlanDraftBuilder.build(
        draft: draft,
        result: result,
        preview: preview,
        titleMaxChars: limits.titleMaxChars,
      );
      final AppliedPlan applied = await ref
          .read(planRepositoryProvider)
          .apply(plan);
      next = SplitState(
        draft: draft,
        result: result,
        preview: preview,
        applied: applied,
      );
    } on Exception {
      next = SplitState(
        draft: draft,
        result: result,
        preview: preview,
        applyError: AppTexts.splitApplyFailed,
      );
    }
    if (ref.mounted) {
      state = next;
    }
  }

  /// Batalkan (RULE-P085): satu transaksi menghapus semua tugas rencana yang
  /// baru diterapkan, juga rencananya. Berhasil membawa pengguna kembali ke
  /// pratinjau (suntingannya masih ada). Batas 10 detik dijaga tampilan.
  Future<PlanUndoResult> undo() async {
    final AppliedPlan? applied = state.applied;
    if (applied == null || state.applying) {
      return PlanUndoResult.nothingToUndo;
    }
    final PlanUndoResult outcome;
    try {
      outcome = await ref.read(planRepositoryProvider).undo(applied.planId);
    } on Exception {
      return PlanUndoResult.failed;
    }
    if (!ref.mounted) {
      return outcome;
    }
    switch (outcome) {
      case PlanUndoResult.undone:
        state = SplitState(
          draft: state.draft,
          result: state.result,
          preview: state.preview,
        );
      case PlanUndoResult.blocked:
      case PlanUndoResult.nothingToUndo:
        state = SplitState(
          draft: state.draft,
          result: state.result,
          preview: state.preview,
          applied: applied,
          undoClosed: true,
        );
      case PlanUndoResult.failed:
        break;
    }
    return outcome;
  }

  Future<void> submit() async {
    if (state.submitting) {
      return;
    }
    final SplitDraft draft = state.draft;
    final SplitFormErrors errors = SplitFormValidator.validate(
      draft,
      today: _today(),
      limits: ref.read(splitLimitsProvider).value ?? SplitLimits.fallback,
    );
    final SplitRequest? request = SplitFormValidator.toRequest(draft);
    if (errors.hasAny || request == null) {
      state = SplitState(draft: draft, errors: errors, notice: errors.estimate);
      return;
    }
    state = SplitState(draft: draft, submitting: true);
    final int attempt = ++_submitAttempt;

    SplitState next;
    try {
      final SplitResult result = await ref
          .read(plannerRepositoryProvider)
          .split(request);
      next = SplitState(
        draft: draft,
        result: result,
        preview: SplitPreview.fromResult(result),
      );
    } on ApiException catch (error) {
      // Dibatalkan atau layar sudah ditutup: tanpa efek samping apa pun.
      if (!_isCurrent(attempt)) {
        return;
      }
      next = _fromError(draft, error);
    } on Exception {
      next = SplitState(draft: draft, failure: _unavailable);
    }
    if (_isCurrent(attempt)) {
      state = next;
    }
  }

  bool _isCurrent(int attempt) => ref.mounted && attempt == _submitAttempt;

  static const SplitFailure _unavailable = SplitFailure(
    kind: SplitFailureKind.unavailable,
    message: AppTexts.splitFailedMessage,
  );

  SplitState _fromError(SplitDraft draft, ApiException error) {
    switch (error.kind) {
      case ApiErrorKind.validation:
        final SplitFormErrors fields = SplitFormErrors.fromServer(
          error.fieldErrors,
        );
        return SplitState(
          draft: draft,
          errors: fields,
          notice: fields.hasAny ? fields.estimate : error.message,
        );
      case ApiErrorKind.consentRequired:
        // Versi consent naik saat layar terbuka: gerbang membaca ulang.
        ref.invalidate(aiConsentProvider);
        return SplitState(draft: draft, notice: error.message);
      case ApiErrorKind.rateLimited:
        {
          final bool daily = error.code == 'daily_limit';
          final Duration? wait = error.retryAfter;
          return SplitState(
            draft: draft,
            failure: SplitFailure(
              kind: daily ? SplitFailureKind.dailyLimit : SplitFailureKind.busy,
              message: error.message,
              retryAfter: wait,
              // Hitung mundur hanya untuk batas per menit; jatah harian
              // kembali pada hitungan jam dan tidak dihitung mundur.
              retryAt: (!daily && wait != null)
                  ? ref.read(clockProvider)().add(wait)
                  : null,
            ),
          );
        }
      case ApiErrorKind.offline:
        return SplitState(
          draft: draft,
          failure: const SplitFailure(
            kind: SplitFailureKind.offline,
            message: AppTexts.splitNeedsInternet,
          ),
        );
      case ApiErrorKind.timeout:
      case ApiErrorKind.unauthenticated:
      case ApiErrorKind.forbidden:
      case ApiErrorKind.unverified:
      case ApiErrorKind.accountInactive:
      case ApiErrorKind.notFound:
      case ApiErrorKind.payloadTooLarge:
      case ApiErrorKind.cursorExpired:
      case ApiErrorKind.serviceUnavailable:
      case ApiErrorKind.server:
      case ApiErrorKind.invalidResponse:
      case ApiErrorKind.unknown:
        return SplitState(draft: draft, failure: _unavailable);
    }
  }

  String _today() =>
      ref.read(dayClockProvider).displayDate(ref.read(clockProvider)());
}
