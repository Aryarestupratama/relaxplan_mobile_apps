import 'dart:async';

import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/consent/ui/ai_consent_gate.dart';
import 'package:relaxplan/features/planner/data/applied_plan.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_conflicts.dart';
import 'package:relaxplan/features/planner/state/split_controller.dart';
import 'package:relaxplan/features/planner/state/split_draft.dart';
import 'package:relaxplan/features/planner/state/split_prefill.dart';
import 'package:relaxplan/features/planner/state/split_preview.dart';
import 'package:relaxplan/features/planner/state/split_state.dart';
import 'package:relaxplan/features/planner/ui/split_applied_view.dart';
import 'package:relaxplan/features/planner/ui/split_failure_view.dart';
import 'package:relaxplan/features/planner/ui/split_form.dart';
import 'package:relaxplan/features/planner/ui/split_header.dart';
import 'package:relaxplan/features/planner/ui/split_loading_view.dart';
import 'package:relaxplan/features/planner/ui/split_preview_view.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/ui/task_form_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Alur Bagi dengan AI (SCR-P13, P14, P17) di balik gerbang consent
/// (ADR-P12). Kembali dari hasil atau galat membawa pengguna ke formulir
/// dengan isian utuh.
class SplitScreen extends ConsumerStatefulWidget {
  const SplitScreen({this.prefill = const SplitPrefill(), super.key});

  final SplitPrefill prefill;

  @override
  ConsumerState<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends ConsumerState<SplitScreen> {
  /// Usulan sudah tiba tetapi penutup animasi memuat (blok merapat, centang,
  /// tahan 300 ms) masih berjalan; Pratinjau menunggu (TASK-P145).
  bool _finishing = false;

  @override
  Widget build(BuildContext context) {
    final SplitPrefill prefill = widget.prefill;
    ref.listen<SplitState>(splitControllerProvider(prefill), (
      SplitState? previous,
      SplitState next,
    ) {
      final bool arrived =
          previous != null &&
          previous.submitting &&
          !next.submitting &&
          next.result != null &&
          next.preview != null &&
          next.applied == null;
      if (arrived && !RbMotion.reduced(context)) {
        setState(() => _finishing = true);
      } else if (_finishing && (next.result == null || next.preview == null)) {
        setState(() => _finishing = false);
      }
    });
    final SplitState state = ref.watch(splitControllerProvider(prefill));
    final SplitController controller = ref.read(
      splitControllerProvider(prefill).notifier,
    );
    // Diambil sejak layar dibuka agar siap saat formulir dikirim.
    ref.watch(splitLimitsProvider);

    final SplitResult? result = state.result;
    final SplitPreview? preview = state.preview;
    final SplitFailure? failure = state.failure;
    final AppliedPlan? applied = state.applied;
    final DateTime Function() now = ref.read(clockProvider);

    final Widget body;
    if (state.submitting ||
        (_finishing && result != null && preview != null && applied == null)) {
      body = SplitLoadingView(
        title: state.draft.title,
        onCancel: controller.cancel,
        ready: !state.submitting,
        onFinished: () => setState(() => _finishing = false),
      );
    } else if (applied != null && result != null) {
      body = SplitAppliedView(
        applied: applied,
        remainingToday: result.remainingToday,
        undoClosed: state.undoClosed,
        now: now,
        onUndo: () => unawaited(_undo(context, controller)),
        onSeeSchedule: () => context.pushReplacement(
          AppRoutes.tasksPath(view: AppRoutes.viewWeek),
        ),
        onHome: () => context.go(AppRoutes.home),
      );
    } else if (result != null && preview != null) {
      body = SplitPreviewView(
        result: result,
        preview: preview,
        now: now(),
        onStep: controller.stepPortion,
        onStart: controller.setStart,
        onEnd: controller.setEnd,
        reminderOffsets: state.draft.reminderOffsets,
        deadline: state.draft.deadline,
        conflicts: ref.watch(splitConflictsProvider(prefill)),
        onMove: (int index) =>
            unawaited(_move(context, controller, preview, index)),
        onRemove: controller.removeDay,
        onEvenOut: controller.evenOut,
        onEdit: controller.backToForm,
        onAddTime: () => controller.backToForm(focusMinutes: true),
        onApply: () => unawaited(controller.apply()),
        applying: state.applying,
        applyError: state.applyError,
      );
    } else if (failure != null) {
      body = SplitFailureView(
        failure: failure,
        onRetry: () => unawaited(controller.submit()),
        onEdit: controller.backToForm,
        onManual: () => unawaited(_manual(context, state.draft)),
        draft: state.draft,
        now: now,
      );
    } else {
      body = SplitForm(prefill: prefill);
    }

    return PopScope<Object?>(
      // Dari hasil sukses (tugas sudah dibuat) tombol kembali keluar dari
      // layar; dari pratinjau atau galat kembali ke formulir.
      canPop: (result == null && failure == null) || applied != null,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          controller.backToForm();
        }
      },
      child: Scaffold(
        // Kepala formulir putih di atas isi abu muda.
        backgroundColor:
            body is SplitForm ||
                body is SplitLoadingView ||
                body is SplitPreviewView ||
                body is SplitAppliedView ||
                body is SplitFailureView
            ? context.rbColors.card
            : null,
        body: SafeArea(
          child: Column(
            children: <Widget>[
              SplitHeader(
                // Memuat dan gagal tetap di langkah 1; sukses dan gagal
                // tanpa judul kepala, sukses juga tanpa tombol kembali.
                step: body is SplitLoadingView || body is SplitFailureView
                    ? 1
                    : _step(applied, result, preview),
                title: body is SplitPreviewView
                    ? AppTexts.splitPreviewTitle
                    : null,
                subtitle: body is SplitForm ? AppTexts.splitIntro : null,
                showBack: body is! SplitAppliedView,
                showTitle:
                    body is! SplitAppliedView &&
                    body is! SplitFailureView &&
                    body is! SplitLoadingView,
              ),
              Expanded(
                child: AiConsentGate(
                  onDeclined: () => context.pop(),
                  child: PageTransitionSwitcher(
                    duration: RbMotion.resolve(context, RbMotion.slow),
                    transitionBuilder:
                        (
                          Widget child,
                          Animation<double> animation,
                          Animation<double> secondary,
                        ) => SharedAxisTransition(
                          animation: animation,
                          secondaryAnimation: secondary,
                          transitionType: SharedAxisTransitionType.horizontal,
                          fillColor: Colors.transparent,
                          child: child,
                        ),
                    child: KeyedSubtree(
                      key: ValueKey<Type>(body.runtimeType),
                      child: body,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Langkah untuk penanda di kepala layar: 1 isian (juga saat memuat atau
  /// gagal), 2 pratinjau, 3 sukses.
  int _step(AppliedPlan? applied, SplitResult? result, SplitPreview? preview) {
    if (applied != null && result != null) {
      return 3;
    }
    return result != null && preview != null ? 2 : 1;
  }

  /// "Batalkan" (10 detik setelah Terapkan): menghapus semua tugas dari
  /// rencana itu. Berhasil kembali ke pratinjau.
  Future<void> _undo(BuildContext context, SplitController controller) async {
    final PlanUndoResult outcome = await controller.undo();
    if (!context.mounted) {
      return;
    }
    Snack.show(context, switch (outcome) {
      PlanUndoResult.undone => AppTexts.splitUndone,
      PlanUndoResult.blocked => AppTexts.splitUndoBlocked,
      PlanUndoResult.nothingToUndo => AppTexts.splitUndoNothing,
      PlanUndoResult.failed => AppTexts.errorGeneric,
    });
  }

  /// "Pindahkan ke hari lain": pemilih tanggal yang hanya menerima hari
  /// tersedia (di dalam rentang, bukan hari yang dilewati, belum dipakai
  /// hari lain). Tanggal hari itu sendiri selalu boleh dipilih.
  Future<void> _move(
    BuildContext context,
    SplitController controller,
    SplitPreview preview,
    int index,
  ) async {
    final Set<String> open = controller.openDatesFor(index);
    if (open.isEmpty || index >= preview.items.length) {
      return;
    }
    final List<String> sorted = open.toList()..sort();
    final DateTime? first = FloatingTime.parseDate(sorted.first);
    final DateTime? last = FloatingTime.parseDate(sorted.last);
    final DateTime? current = FloatingTime.parseDate(preview.items[index].date);
    if (first == null || last == null || current == null) {
      return;
    }
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: first,
      lastDate: last,
      helpText: AppTexts.splitMoveHelp,
      selectableDayPredicate: (DateTime day) =>
          open.contains(FloatingTime.formatDate(day)),
    );
    if (picked != null) {
      controller.moveDay(index, FloatingTime.formatDate(picked));
    }
  }

  /// "Atur jadwal sendiri": formulir tugas biasa dengan isian yang sudah
  /// ada. Layar ini ditutup bila tugasnya jadi dibuat.
  Future<void> _manual(BuildContext context, SplitDraft draft) async {
    final TaskFormOutcome? outcome = await openTaskForm(
      context,
      prefill: TaskDraft(
        title: draft.title,
        categoryId: draft.categoryId,
        dueDate: draft.deadline,
      ),
    );
    if (outcome == TaskFormOutcome.created && context.mounted) {
      // Tutup lewat router: `PopScope` hanya menahan tombol kembali.
      context.pop();
    }
  }
}
