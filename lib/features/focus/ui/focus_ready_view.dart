import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_providers.dart';
import 'package:relaxplan/features/focus/ui/focus_task_card.dart';
import 'package:relaxplan/features/focus/ui/focus_task_picker.dart';
import 'package:relaxplan/features/focus/ui/focus_timer_dial.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Fokus: siap mulai (SCR-P27, mockup 22). Hanya cincin timer, tugas
/// opsional, urutan sesi, dan tombol mulai. Istirahat tidak dipilih di sini:
/// ditawarkan setelah sesi fokus selesai.
class FocusReadyView extends ConsumerStatefulWidget {
  const FocusReadyView({super.key, this.initialTaskId});

  /// Tugas yang sudah terikat saat layar dibuka (mis. dari Detail tugas).
  final String? initialTaskId;

  @override
  ConsumerState<FocusReadyView> createState() => _FocusReadyViewState();
}

class _FocusReadyViewState extends ConsumerState<FocusReadyView> {
  String? _taskId;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _taskId = widget.initialTaskId;
  }

  Future<void> _pickTask() async {
    final String? picked = await FocusTaskPicker.show(context);
    if (picked != null && mounted) {
      setState(() => _taskId = picked);
    }
  }

  Future<void> _start({required bool withTask}) async {
    if (_starting) {
      return;
    }
    setState(() => _starting = true);
    final bool started = await ref
        .read(focusControllerProvider.notifier)
        .start(taskId: withTask ? _taskId : null);
    if (!mounted) {
      return;
    }
    setState(() => _starting = false);
    if (!started) {
      Snack.show(context, AppTexts.focusStartFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final int minutes = ref.watch(focusMinutesProvider)(FocusKind.focus);
    final int cycles = ref.watch(focusCyclesProvider);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          space.screenPadding,
          space.sm,
          space.screenPadding,
          space.screenPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SizedBox(height: space.sm),
                    Center(
                      child: FocusTimerDial(
                        plate: true,
                        remaining: Duration(minutes: minutes),
                        plannedSeconds: minutes * Duration.secondsPerMinute,
                        fullRing: true,
                        caption: AppTexts.focusRingCaption,
                        track: colors.soft,
                      ),
                    ),
                    SizedBox(height: space.sectionGap),
                    FocusTaskCard(taskId: _taskId, onPick: _pickTask),
                    SizedBox(height: space.sm),
                    Text(
                      AppTexts.focusSessionToday(1, cycles),
                      style: text.small.copyWith(color: colors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: space.md),
            TapShrink(
              child: FilledButton(
                key: const Key('focus_start_button'),
                onPressed: _starting
                    ? null
                    : () => unawaited(_start(withTask: true)),
                style: FilledButton.styleFrom(
                  elevation: 4,
                  shadowColor: colors.primary,
                ),
                child: const Text(AppTexts.focusStart),
              ),
            ),
            if (_taskId != null)
              Center(
                child: TextButton(
                  key: const Key('focus_start_no_task_button'),
                  onPressed: _starting
                      ? null
                      : () => unawaited(_start(withTask: false)),
                  child: const Text(
                    AppTexts.focusStartNoTask,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
