import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/consent/ui/ai_consent_gate.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_controller.dart';
import 'package:relaxplan/features/planner/state/split_draft.dart';
import 'package:relaxplan/features/planner/state/split_prefill.dart';
import 'package:relaxplan/features/planner/state/split_state.dart';
import 'package:relaxplan/features/planner/ui/split_failure_view.dart';
import 'package:relaxplan/features/planner/ui/split_form.dart';
import 'package:relaxplan/features/planner/ui/split_loading_view.dart';
import 'package:relaxplan/features/planner/ui/split_result_view.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/ui/task_form_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';

/// Alur Bagi dengan AI (SCR-P13, P14, P17) di balik gerbang consent
/// (ADR-P12). Kembali dari hasil atau galat membawa pengguna ke formulir
/// dengan isian utuh.
class SplitScreen extends ConsumerWidget {
  const SplitScreen({this.prefill = const SplitPrefill(), super.key});

  final SplitPrefill prefill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SplitState state = ref.watch(splitControllerProvider(prefill));
    final SplitController controller = ref.read(
      splitControllerProvider(prefill).notifier,
    );
    // Diambil sejak layar dibuka agar siap saat formulir dikirim.
    ref.watch(splitLimitsProvider);

    final SplitResult? result = state.result;
    final SplitFailure? failure = state.failure;

    final Widget body;
    if (state.submitting) {
      body = const SplitLoadingView();
    } else if (result != null) {
      body = SplitResultView(result: result, onEdit: controller.backToForm);
    } else if (failure != null) {
      body = SplitFailureView(
        failure: failure,
        onRetry: () => unawaited(controller.submit()),
        onEdit: controller.backToForm,
        onManual: () => unawaited(_manual(context, state.draft)),
      );
    } else {
      body = SplitForm(prefill: prefill);
    }

    return PopScope<Object?>(
      canPop: result == null && failure == null,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          controller.backToForm();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text(AppTexts.splitTitle)),
        body: SafeArea(
          child: AiConsentGate(onDeclined: () => context.pop(), child: body),
        ),
      ),
    );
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
