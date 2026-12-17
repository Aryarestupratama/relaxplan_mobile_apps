import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/focus/data/focus_values.dart';
import 'package:relaxplan/features/focus/state/focus_controller.dart';
import 'package:relaxplan/features/focus/state/focus_providers.dart';
import 'package:relaxplan/features/focus/ui/focus_task_card.dart';
import 'package:relaxplan/features/focus/ui/focus_task_picker.dart';
import 'package:relaxplan/features/focus/ui/focus_timer_dial.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/app_segmented_control.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Fokus: siap mulai (SCR-P27, mockup 22). Pilihan Fokus, Singkat, atau
/// Panjang; cincin berisi lama sesi (menurut pengaturan Pomodoro) dengan
/// "+5 menit" di bawahnya; tugas opsional; dan tombol mulai selebar layar.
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
                  label: AppTexts.focusKindShort,
                ),
                AppSegment<String>(
                  value: FocusKind.longBreak,
                  label: AppTexts.focusKindLong,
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
                caption: _isFocus
                    ? AppTexts.focusRingCaption
                    : _kind == FocusKind.shortBreak
                    ? AppTexts.focusKindShort
                    : AppTexts.focusKindLong,
                track: colors.softLavender,
              ),
            ),
            SizedBox(height: space.md),
            Center(
              child: AppChip(
                key: const Key('focus_extend_chip'),
                label: AppTexts.focusExtendChip(
                  AppConstants.focusExtraStepMinutes,
                ),
                background: colors.card,
                onTap: canExtend ? _extend : null,
              ),
            ),
            SizedBox(height: space.sectionGap),
            if (_isFocus) ...<Widget>[
              FocusTaskCard(taskId: _taskId, onPick: _pickTask),
              SizedBox(height: space.md),
              Text(
                AppTexts.focusSessionToday(1, cycles),
                style: text.small.copyWith(color: colors.textSecondary),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: space.lg),
            ],
            FilledButton(
              key: const Key('focus_start_button'),
              onPressed: _starting
                  ? null
                  : () => unawaited(_start(withTask: true)),
              child: Text(
                _isFocus ? AppTexts.focusStart : AppTexts.focusStartBreak,
              ),
            ),
            if (_isFocus && _taskId != null)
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
