import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_reminder_options.dart';

/// Daftar baris info Detail tugas (mockup 12): tanggal dan waktu, ingatkan,
/// ulangi, prioritas, estimasi; ikon dan teks, dipisah garis tipis. Baris
/// yang datanya tidak ada tidak ditampilkan. Status "Dikerjakan" (tidak di
/// mockup) dipertahankan sebagai baris yang sama.
class TaskDetailInfo extends StatelessWidget {
  const TaskDetailInfo({super.key, required this.task, required this.now});

  final Task task;
  final DateTime now;

  /// Teks waktu: "10.30 - 12.30", "10.30" (hanya mulai), atau jam tenggat.
  static String? timeText(Task task) {
    final String? start = task.startTime;
    final String? end = task.endTime;
    if (start != null) {
      return end == null
          ? TaskLabels.time(start)
          : '${TaskLabels.time(start)} - ${TaskLabels.time(end)}';
    }
    final String? due = task.dueTime;
    return due == null ? null : TaskLabels.time(due);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final String? date = task.dueDate;
    final String? time = timeText(task);
    final int? estimate = task.estimateMinutes;
    final RepeatRule? repeat = RepeatRule.parse(task.repeatRule);
    final List<int> offsets = date == null
        ? const <int>[]
        : TaskReminderOptions.parse(task.reminderOffsets);
    final String when = <String>[
      if (date != null) TaskLabels.shortFormDate(date, now: now),
      ?time,
    ].join(' · ');

    final List<Widget> rows = <Widget>[
      if (when.isNotEmpty)
        _InfoRow(
          key: Key(date != null ? 'task_detail_date' : 'task_detail_time'),
          icon: RbIcons.calendar,
          label: date != null
              ? AppTexts.detailDateLabel
              : AppTexts.detailTimeLabel,
          value: when,
        ),
      if (offsets.isNotEmpty)
        _InfoRow(
          key: const Key('task_detail_remind'),
          icon: RbIcons.bell,
          label: AppTexts.chipRemind,
          value: offsets.length == 1
              ? AppTexts.detailRemindAt(
                  TaskReminderOptions.chipLabel(task.reminderOffsets),
                )
              : TaskReminderOptions.chipLabel(task.reminderOffsets),
        ),
      if (repeat != null)
        _InfoRow(
          key: const Key('task_detail_repeat'),
          icon: RbIcons.statCycle,
          label: AppTexts.repeatLabel,
          value: TaskLabels.repeat(repeat),
        ),
      _InfoRow(
        key: const Key('task_detail_priority'),
        icon: RbIcons.flagFilled,
        iconColor: switch (task.priority) {
          TaskPriority.high => colors.priorityHigh,
          TaskPriority.low => colors.priorityLow,
          _ => colors.priorityMedium,
        },
        label: AppTexts.priorityLabel,
        value: TaskLabels.priority(task.priority),
      ),
      if (estimate != null)
        _InfoRow(
          key: const Key('task_detail_estimate'),
          icon: RbIcons.estimate,
          label: AppTexts.chipEstimate,
          value: AppTexts.detailEstimate(TaskLabels.estimate(estimate)),
        ),
      if (task.status == TaskStatus.doing)
        _InfoRow(
          key: const Key('task_detail_status'),
          icon: RbIcons.doing,
          label: AppTexts.detailStatusLabel,
          value: TaskLabels.status(task.status),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final Widget row in rows) ...<Widget>[
          row,
          Divider(
            height: RbSize.borderWidth,
            thickness: RbSize.borderWidth,
            color: colors.hairline,
          ),
        ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor,
  });

  final IconData icon;
  final Color? iconColor;

  /// Hanya untuk pembaca layar.
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Semantics(
      container: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: space.sm),
          child: Row(
            children: <Widget>[
              Icon(
                icon,
                size: RbSize.iconSmall,
                color: iconColor ?? colors.primary,
              ),
              SizedBox(width: space.md),
              Expanded(child: Text(value, style: context.rbText.body)),
            ],
          ),
        ),
      ),
    );
  }
}
