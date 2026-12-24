import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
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
  final ScrollController _quickScroll = ScrollController();

  @override
  void dispose() {
    _quickScroll.dispose();
    super.dispose();
  }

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

    return TaskSubSheetScaffold(
      title: AppTexts.estimateSheetTitle,
      onDone: _done,
      backKey: const Key('task_estimate_back'),
      doneKey: const Key('task_estimate_done'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              IconButton.outlined(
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
                        style: text.h1,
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
              IconButton.outlined(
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
          SizedBox(height: space.lg),
          Row(
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  controller: _quickScroll,
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      for (final int option in TaskEstimateOptions.quick)
                        Padding(
                          padding: EdgeInsets.only(right: space.sm),
                          // Mengetuk pilihan yang aktif melepas estimasi.
                          child: ChoiceChip(
                            key: Key('task_estimate_quick_$option'),
                            label: Text(TaskEstimateOptions.quickLabel(option)),
                            shape: const StadiumBorder(),
                            selected: minutes == option,
                            showCheckmark: true,
                            materialTapTargetSize:
                                MaterialTapTargetSize.padded,
                            onSelected: (_) => setState(
                              () => _minutes = minutes == option
                                  ? null
                                  : option,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: AppTexts.estimateQuickTitle,
                onPressed: () {
                  if (_quickScroll.hasClients) {
                    _quickScroll.jumpTo(_quickScroll.position.maxScrollExtent);
                  }
                },
                icon: Icon(RbIcons.chevronRight, color: colors.primary),
              ),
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
