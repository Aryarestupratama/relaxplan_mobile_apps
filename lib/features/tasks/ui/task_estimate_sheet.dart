import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_sub_sheet.dart';

/// Hasil sub-sheet Estimasi; [minutes] null berarti tanpa estimasi.
class TaskEstimateResult {
  const TaskEstimateResult(this.minutes);

  final int? minutes;
}

/// Langkah stepper dan pilihan cepat (menit). "Seharian" = 8 jam
/// `[Assumption]`, OQ-P89.
abstract final class TaskEstimateOptions {
  static const int step = 30;
  static const int defaultMinutes = 60;
  static const int allDayMinutes = 480;
  static const List<int> quick = <int>[60, 120, 240, allDayMinutes];

  static String quickLabel(int minutes) => minutes == allDayMinutes
      ? AppTexts.estimateAllDay
      : TaskLabels.estimate(minutes);
}

/// Sub-sheet Estimasi: stepper, perkiraan sesi Pomodoro (FR-P023a), pilihan
/// cepat, dan keterangan pemakaian oleh Bagi dengan AI (FR-P012a).
Future<TaskEstimateResult?> showTaskEstimateSheet(
  BuildContext context, {
  required int? initialMinutes,
  int focusMinutes = AppConstants.defaultPomodoroFocusMinutes,
}) {
  return showTaskSubSheet<TaskEstimateResult>(
    context,
    builder: (_) => _TaskEstimateSheet(
      initialMinutes: initialMinutes,
      focusMinutes: focusMinutes,
    ),
  );
}

class _TaskEstimateSheet extends StatefulWidget {
  const _TaskEstimateSheet({
    required this.initialMinutes,
    required this.focusMinutes,
  });

  final int? initialMinutes;
  final int focusMinutes;

  @override
  State<_TaskEstimateSheet> createState() => _TaskEstimateSheetState();
}

class _TaskEstimateSheetState extends State<_TaskEstimateSheet> {
  late int? _minutes = widget.initialMinutes;
  void _done() => Navigator.of(context).pop(TaskEstimateResult(_minutes));

  void _more() {
    final int? current = _minutes;
    final int next = current == null
        ? TaskEstimateOptions.defaultMinutes
        : ((current ~/ TaskEstimateOptions.step) + 1) *
              TaskEstimateOptions.step;
    setState(
      () => _minutes = next > AppConstants.estimateMaxMinutes
          ? AppConstants.estimateMaxMinutes
          : next,
    );
  }

  void _less() {
    final int? current = _minutes;
    if (current == null) {
      return;
    }
    final int prev = current % TaskEstimateOptions.step == 0
        ? current - TaskEstimateOptions.step
        : (current ~/ TaskEstimateOptions.step) * TaskEstimateOptions.step;
    setState(
      () => _minutes = prev < TaskEstimateOptions.step
          ? TaskEstimateOptions.step
          : prev,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final int? minutes = _minutes;
    final bool canLess = minutes != null && minutes > TaskEstimateOptions.step;
    final bool canMore =
        minutes == null || minutes < AppConstants.estimateMaxMinutes;

    final ButtonStyle round = IconButton.styleFrom(
      backgroundColor: colors.card,
      disabledBackgroundColor: colors.card,
      foregroundColor: colors.primary,
    );

    return TaskSubSheetScaffold(
      title: AppTexts.estimateSheetTitle,
      onDone: _done,
      backKey: const Key('task_estimate_back'),
      doneKey: const Key('task_estimate_done'),
      footerDivider: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceAlt,
              borderRadius: RbRadius.group,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: space.xl,
                vertical: space.lg,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  IconButton(
                    style: round,
                    key: const Key('task_estimate_less'),
                    tooltip: AppTexts.estimateLess,
                    constraints: const BoxConstraints(
                      minWidth: RbSize.touchTarget,
                      minHeight: RbSize.touchTarget,
                    ),
                    onPressed: canLess ? _less : null,
                    icon: const Icon(RbIcons.minus),
                  ),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            minutes == null
                                ? AppTexts.estimateUnset
                                : TaskLabels.estimate(minutes),
                            key: const Key('task_estimate_value'),
                            style: text.h1.copyWith(color: colors.text),
                            textAlign: TextAlign.center,
                          ),
                          if (minutes != null) ...<Widget>[
                            Text(
                              AppTexts.estimateEquals(minutes),
                              style: text.caption,
                              textAlign: TextAlign.center,
                            ),
                            // FR-P023a: dibulatkan ke atas.
                            Text(
                              AppTexts.estimatePomodoro(
                                (minutes / widget.focusMinutes).ceil(),
                              ),
                              key: const Key('task_estimate_pomodoro'),
                              style: text.caption,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    style: round,
                    key: const Key('task_estimate_more'),
                    tooltip: AppTexts.estimateMore,
                    constraints: const BoxConstraints(
                      minWidth: RbSize.touchTarget,
                      minHeight: RbSize.touchTarget,
                    ),
                    onPressed: canMore ? _more : null,
                    icon: const Icon(RbIcons.add),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: space.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final (int i, int option)
                  in TaskEstimateOptions.quick.indexed) ...<Widget>[
                if (i > 0) SizedBox(width: space.sm),
                Expanded(
                  // Mengetuk pilihan yang aktif melepas estimasi.
                  child: _QuickChip(
                    key: Key('task_estimate_quick_$option'),
                    label: TaskEstimateOptions.quickLabel(option),
                    selected: minutes == option,
                    onTap: () => setState(
                      () => _minutes = minutes == option ? null : option,
                    ),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: space.md),
          Text(
            AppTexts.estimateAiNote,
            key: const Key('task_estimate_ai_card'),
            style: text.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Pilihan cepat berbentuk pil; terpilih berwarna `primary`.
class _QuickChip extends StatelessWidget {
  const _QuickChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.primary : colors.surfaceAlt,
        borderRadius: RbRadius.pill,
        child: InkWell(
          borderRadius: RbRadius.pill,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
            child: Center(
              heightFactor: 1,
              child: Padding(
                padding: EdgeInsets.all(context.rbSpace.xs),
                child: Text(
                  label,
                  style: context.rbText.caption.copyWith(
                    color: selected ? colors.onPrimary : colors.text,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
