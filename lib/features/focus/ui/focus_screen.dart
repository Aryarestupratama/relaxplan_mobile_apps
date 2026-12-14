import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/focus/data/active_focus.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/focus/ui/focus_break_view.dart';
import 'package:relaxplan/features/focus/ui/focus_pomodoro_editor.dart';
import 'package:relaxplan/features/focus/ui/focus_ready_view.dart';
import 'package:relaxplan/features/focus/ui/focus_running_view.dart';
import 'package:relaxplan/features/focus/ui/focus_session_chip.dart';
import 'package:relaxplan/features/focus/ui/focus_summary_view.dart';

/// Fokus (SCR-P27, P28, P30; FR-P023): layar imersif tanpa navigasi bawah,
/// dengan tombol tutup. Semua keadaan berasal dari [FocusController]. Layar
/// ini bekerja penuh tanpa internet (data lokal).
class FocusScreen extends ConsumerWidget {
  const FocusScreen({super.key, this.taskId});

  /// Tugas yang diikat sejak awal (dari Detail tugas); opsional.
  final String? taskId;

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  static String _title(FocusState state) {
    if (state is FocusRunning && state.session.isBreak) {
      return state.session.kind == FocusKind.longBreak
          ? AppTexts.focusBreakLongTitle
          : AppTexts.focusBreakShortTitle;
    }
    return AppTexts.focusTitle;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final FocusState state = ref.watch(focusControllerProvider);
    final bool onBreak = state is FocusRunning && state.session.isBreak;
    // Istirahat: kepala layar berlatar pastel mint, menyatu dengan panel di
    // badan (Design 7, SCR-P29, mockup 19).
    final Color? background = onBreak ? context.rbColors.softMint : null;
    final bool ready = state is FocusIdle;
    final ActiveFocus? focusing = switch (state) {
      FocusRunning(:final session) when !session.isBreak => session,
      _ => null,
    };
    final ActiveFocus? resting = switch (state) {
      FocusRunning(:final session) when session.isBreak => session,
      _ => null,
    };

    final bool done = state is FocusSummary && !state.result.isBreak;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: background,
        surfaceTintColor: background,
        scrolledUnderElevation: 0,
        leading: IconButton(
          key: const Key('focus_close_button'),
          tooltip: AppTexts.close,
          onPressed: () => _close(context),
          // Siap mulai memakai panah kembali (mockup 17); keadaan lain tetap
          // X karena menutup tidak menghentikan sesi.
          icon: Icon(
            ready ? RbIcons.back : RbIcons.close,
            color: context.rbColors.primary,
          ),
        ),
        centerTitle: focusing != null || resting != null,
        title: Semantics(
          header: true,
          child: focusing != null
              ? FocusSessionChip(
                  icon: RbIcons.wave,
                  label: AppTexts.focusRunningChip(
                    focusing.cycle,
                    focusing.cycles,
                  ),
                )
              : resting != null
              ? FocusSessionChip(
                  background: context.rbColors.card,
                  label: AppTexts.focusBreakChip(
                    _title(state),
                    resting.plannedSeconds ~/ Duration.secondsPerMinute,
                  ),
                )
              : done
              ? null
              : Text(_title(state)),
        ),
        actions: <Widget>[
          if (ready || done || focusing != null || resting != null)
            IconButton(
              key: const Key('focus_settings_button'),
              tooltip: AppTexts.focusSettingsOpen,
              constraints: const BoxConstraints(
                minWidth: RbSize.touchTarget,
                minHeight: RbSize.touchTarget,
              ),
              onPressed: () =>
                  unawaited(FocusPomodoroEditor.open(context, ref)),
              // Lingkaran seperti tombol di bar atas lain; putih di atas
              // panel istirahat.
              icon: Container(
                width: RbSize.circleButton,
                height: RbSize.circleButton,
                decoration: BoxDecoration(
                  color: onBreak
                      ? context.rbColors.card
                      : context.rbColors.surfaceAlt,
                  shape: BoxShape.circle,
                ),
                child: Icon(RbIcons.settings, color: context.rbColors.primary),
              ),
            ),
        ],
      ),
      body: switch (state) {
        FocusIdle() => FocusReadyView(initialTaskId: taskId),
        FocusRunning(:final session) when session.isBreak => FocusBreakView(
          session: session,
        ),
        FocusRunning(:final session) => FocusRunningView(session: session),
        FocusSummary(:final result) => FocusSummaryView(
          result: result,
          onFinish: () => _close(context),
        ),
      },
    );
  }
}
