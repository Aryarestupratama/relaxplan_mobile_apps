import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/focus/data/active_focus.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_state.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/focus/ui/focus_break_view.dart';
import 'package:relaxplan/features/focus/ui/focus_exit_dialog.dart';
import 'package:relaxplan/features/focus/ui/focus_pomodoro_editor.dart';
import 'package:relaxplan/features/focus/ui/focus_ready_view.dart';
import 'package:relaxplan/features/focus/ui/focus_running_view.dart';
import 'package:relaxplan/features/focus/ui/focus_session_chip.dart';
import 'package:relaxplan/features/focus/ui/focus_stopped_view.dart';
import 'package:relaxplan/features/focus/ui/focus_summary_view.dart';
import 'package:relaxplan/features/focus/ui/focus_wakelock_guard.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Fokus (SCR-P27, P28, P30; FR-P023; mockup 22 sampai 27): siap mulai dan
/// timer berjalan berlatar lavender tanpa bar atas. Saat timer berjalan,
/// tombol kembali membuka dialog keluar (keluar menghentikan sesi). Semua keadaan berasal dari [FocusController]. Layar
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

  Future<void> _confirmExit(BuildContext context, WidgetRef ref) async {
    final bool leave = await FocusExitDialog.show(context);
    if (!leave || !context.mounted) {
      return;
    }
    final bool stopped = await ref
        .read(focusControllerProvider.notifier)
        .stop();
    if (!stopped &&
        context.mounted &&
        ref.read(focusControllerProvider) is FocusRunning) {
      Snack.show(context, AppTexts.focusStopFailed);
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

  /// Satu kunci per fase; pergantian fase (siap, fokus, istirahat, dihentikan,
  /// ringkasan) memudar 300 ms, perubahan di dalam fase yang sama tidak.
  static String _phase(FocusState state) => switch (state) {
    FocusIdle() => 'ready',
    FocusRunning(:final session) => session.isBreak ? 'break' : 'focus',
    FocusSummary(:final result) =>
      result.isBreak
          ? 'summary_break'
          : (result.completed ? 'summary' : 'stopped'),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final FocusState state = ref.watch(focusControllerProvider);
    final bool onBreak = state is FocusRunning && state.session.isBreak;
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
    // Sesi dihentikan lebih awal (mockup 26): tanpa X dan tanpa gerigi.
    final bool stopped =
        state is FocusSummary &&
        !state.result.isBreak &&
        !state.result.completed;
    // Siap mulai, timer berjalan, istirahat, dan sesi dihentikan berlatar
    // `tint` tema (mockup 22, 23, 26, 27).
    final Color? background = (ready || focusing != null || onBreak || stopped)
        ? context.rbColors.tint
        : null;

    return FocusWakelockGuard(
      child: PopScope(
        canPop: focusing == null,
        onPopInvokedWithResult: (bool didPop, Object? result) {
          if (!didPop && focusing != null) {
            unawaited(_confirmExit(context, ref));
          }
        },
        child: Scaffold(
          backgroundColor: background,
          // Timer berjalan: tanpa bar sama sekali (mockup 23, 24).
          appBar: focusing != null
              ? null
              : AppBar(
                  backgroundColor: background,
                  surfaceTintColor: background,
                  scrolledUnderElevation: 0,
                  automaticallyImplyLeading: false,
                  leading: (ready || onBreak || stopped || focusing != null)
                      ? null
                      : IconButton(
                          key: const Key('focus_close_button'),
                          tooltip: AppTexts.close,
                          onPressed: () => _close(context),
                          icon: Icon(
                            RbIcons.close,
                            color: context.rbColors.primary,
                          ),
                        ),
                  centerTitle: resting != null,
                  title: Semantics(
                    header: true,
                    child: resting != null
                        ? FocusSessionChip(
                            background: context.rbColors.card,
                            label: _title(state),
                          )
                        : (done || ready)
                        ? null
                        : Text(_title(state)),
                  ),
                  actions: <Widget>[
                    if (done && !stopped)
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
                            color: context.rbColors.surfaceAlt,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            RbIcons.settings,
                            color: context.rbColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
          body: AnimatedSwitcher(
            duration: RbMotion.resolve(context, RbMotion.appearShort),
            switchInCurve: RbMotion.appear,
            layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
              fit: StackFit.expand,
              children: <Widget>[...previous, ?current],
            ),
            child: KeyedSubtree(
              key: ValueKey<String>(_phase(state)),
              child: switch (state) {
                FocusIdle() => FocusReadyView(initialTaskId: taskId),
                FocusRunning(:final session) when session.isBreak =>
                  FocusBreakView(session: session),
                FocusRunning(:final session) => FocusRunningView(
                  session: session,
                ),
                FocusSummary(:final result)
                    when !result.isBreak && !result.completed =>
                  FocusStoppedView(result: result),
                FocusSummary(:final result) => FocusSummaryView(
                  result: result,
                  onFinish: () => _close(context),
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}
