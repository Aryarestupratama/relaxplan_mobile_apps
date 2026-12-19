import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_sub_sheet.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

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
  static const List<int> quick = <int>[30, 60, 120, 180, allDayMinutes];

  static String quickLabel(int minutes) => minutes == allDayMinutes
      ? AppTexts.estimateAllDay
      : TaskLabels.estimate(minutes);
}

/// Sub-sheet Estimasi (mockup 10): stepper, pilihan cepat, perkiraan sesi
/// Pomodoro (FR-P023a), dan kartu "Untuk apa estimasi ini?" (FR-P012a,
/// TASK-P128).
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

    return TaskSubSheetScaffold(
      title: AppTexts.estimateSheetTitle,
      hint: AppTexts.estimateSheetHint,
      onDone: _done,
      backKey: const Key('task_estimate_back'),
      doneKey: const Key('task_estimate_done'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: colors.border),
              borderRadius: RbRadius.input,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: space.md,
                horizontal: space.md,
              ),
              child: Row(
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
                            style: text.h2,
                            textAlign: TextAlign.center,
                          ),
                          if (minutes != null)
                            Text(
                              AppTexts.estimatePomodoro(
                                // Dibulatkan ke atas.
                                (minutes / widget.focusMinutes).ceil(),
                              ),
                              key: const Key('task_estimate_pomodoro'),
                              style: text.caption.copyWith(
                                color: colors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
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
            ),
          ),
          SizedBox(height: space.md),
          Semantics(
            header: true,
            child: Text(AppTexts.estimateQuickTitle, style: text.button),
          ),
          SizedBox(height: space.sm),
          Wrap(
            spacing: space.sm,
            runSpacing: space.sm,
            children: <Widget>[
              for (final int option in TaskEstimateOptions.quick)
                // Mengetuk pilihan yang aktif melepas estimasi.
                ChoiceChip(
                  key: Key('task_estimate_quick_$option'),
                  label: Text(TaskEstimateOptions.quickLabel(option)),
                  selected: minutes == option,
                  showCheckmark: true,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) => setState(
                    () => _minutes = minutes == option ? null : option,
                  ),
                ),
            ],
          ),
          SizedBox(height: space.md),
          const _AiEstimateCard(),
        ],
      ),
    );
  }
}

/// Kartu penjelasan di bawah pilihan cepat (mockup 10): estimasi dipakai
/// Bagi dengan AI untuk menyarankan waktu per hari (FR-P012a). Hanya
/// keterangan; tanpa klaim ilmiah (FR-P017).
class _AiEstimateCard extends StatelessWidget {
  const _AiEstimateCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    return SurfaceCard(
      key: const Key('task_estimate_ai_card'),
      color: colors.softLavender,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ExcludeSemantics(
            child: Container(
              width: RbSize.categoryIconCircle,
              height: RbSize.categoryIconCircle,
              decoration: BoxDecoration(
                color: colors.card.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: Icon(RbIcons.ai, size: RbSize.icon, color: colors.primary),
            ),
          ),
          SizedBox(width: space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(AppTexts.estimateAiCardTitle, style: text.h3),
                SizedBox(height: space.xs),
                Text(AppTexts.estimateAiCardBody, style: text.small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
