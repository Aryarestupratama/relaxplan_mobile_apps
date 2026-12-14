import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_providers.dart';
import 'package:relaxplan/features/focus/ui/focus_cycle_dots.dart';
import 'package:relaxplan/features/focus/ui/focus_jeda_hint.dart';
import 'package:relaxplan/features/focus/ui/focus_task_card.dart';
import 'package:relaxplan/features/focus/ui/focus_task_picker.dart';
import 'package:relaxplan/features/focus/ui/focus_timer_dial.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/app_segmented_control.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Fokus: siap mulai (SCR-P27, mockup 17). Pilihan Fokus, Istirahat singkat,
/// atau Istirahat panjang; cincin berisi lama sesi (menurut pengaturan
/// Pomodoro) dengan "+5 menit"; tugas opsional; dan tombol mulai bulat.
/// Tidak ada yang dipaksa: layar bisa ditutup kapan saja.
class FocusReadyView extends ConsumerStatefulWidget {
  const FocusReadyView({super.key, this.initialTaskId});

  /// Tugas yang sudah terikat saat layar dibuka (mis. dari Detail tugas).
  final String? initialTaskId;

  @override
  ConsumerState<FocusReadyView> createState() => _FocusReadyViewState();
}

class _FocusReadyViewState extends ConsumerState<FocusReadyView> {
  String? _taskId;
  String _kind = FocusKind.focus;
  int _extraMinutes = 0;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _taskId = widget.initialTaskId;
  }

  bool get _isFocus => _kind == FocusKind.focus;

  void _selectKind(String kind) {
    if (kind != _kind) {
      setState(() {
        _kind = kind;
        _extraMinutes = 0;
      });
    }
  }

  void _extend() {
    setState(() {
      _extraMinutes = (_extraMinutes + AppConstants.focusExtraStepMinutes)
          .clamp(0, AppConstants.focusExtraMaxMinutes)
          .toInt();
    });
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
        .start(
          taskId: withTask ? _taskId : null,
          kind: _kind,
          extraMinutes: _extraMinutes,
        );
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
    final int baseMinutes = ref.watch(focusMinutesProvider)(_kind);
    final int cycles = ref.watch(focusCyclesProvider);
    final int minutes = baseMinutes + _extraMinutes;
    final bool canExtend = _extraMinutes < AppConstants.focusExtraMaxMinutes;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          space.screenPadding,
          space.sm,
          space.screenPadding,
          space.screenPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppSegmentedControl<String>(
              segments: const <AppSegment<String>>[
                AppSegment<String>(
                  value: FocusKind.focus,
                  label: AppTexts.focusTitle,
                ),
                AppSegment<String>(
                  value: FocusKind.shortBreak,
                  label: AppTexts.focusBreakShortTitle,
                ),
                AppSegment<String>(
                  value: FocusKind.longBreak,
                  label: AppTexts.focusBreakLongTitle,
                ),
              ],
              selected: _kind,
              onChanged: _selectKind,
            ),
            SizedBox(height: space.sectionGap),
            Center(
              child: FocusTimerDial(
                remaining: Duration(minutes: minutes),
                plannedSeconds: minutes * Duration.secondsPerMinute,
                fullRing: true,
                footer: AppChip(
                  key: const Key('focus_extend_chip'),
                  label: AppTexts.focusExtendChip(
                    AppConstants.focusExtraStepMinutes,
                  ),
                  onTap: canExtend ? _extend : null,
                ),
              ),
            ),
            SizedBox(height: space.sectionGap),
            if (_isFocus) ...<Widget>[
              FocusTaskCard(taskId: _taskId, onPick: _pickTask),
              SizedBox(height: space.md),
              Text(
                AppTexts.focusSessionOf(1, cycles),
                style: text.small.copyWith(color: colors.textSecondary),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: space.sm),
              FocusCycleDots(sessions: cycles),
              SizedBox(height: space.lg),
            ],
            Center(
              child: IconButton.filled(
                key: const Key('focus_start_button'),
                tooltip: _isFocus
                    ? AppTexts.focusStart
                    : AppTexts.focusStartBreak,
                onPressed: _starting
                    ? null
                    : () => unawaited(_start(withTask: true)),
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(RbSize.focusPlayButton),
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                ),
                icon: const Icon(RbIcons.play, size: RbSize.icon),
              ),
            ),
            if (_isFocus && _taskId != null)
              Center(
                child: TextButton(
                  key: const Key('focus_start_no_task_button'),
                  onPressed: _starting
                      ? null
                      : () => unawaited(_start(withTask: false)),
                  child: const Text(AppTexts.focusStartNoTask),
                ),
              ),
            SizedBox(height: space.md),
            if (_isFocus) const FocusJedaHint(),
          ],
        ),
      ),
    );
  }
}
