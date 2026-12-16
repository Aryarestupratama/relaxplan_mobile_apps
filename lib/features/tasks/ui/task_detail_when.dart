import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_reminder_options.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';

/// Daftar baris info Detail tugas (mockup 12): Tanggal, Waktu, Prioritas,
/// Ingatkan, dipisah garis tipis; ikon dan label di kiri, nilai di kanan.
/// Baris yang datanya tidak ada tidak ditampilkan. Estimasi dan status
/// "Dikerjakan" (tidak di mockup) dipertahankan sebagai baris yang sama.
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
    final text = context.rbText;
    final String? date = task.dueDate;
    final String? time = timeText(task);
    final int? estimate = task.estimateMinutes;
    final bool isAi = task.source == TaskSource.ai;
    final List<int> offsets = date == null
        ? const <int>[]
        : TaskReminderOptions.parse(task.reminderOffsets);
    final bool hasRemind = offsets.isNotEmpty;

    final List<Widget> rows = <Widget>[
      if (date != null)
        _InfoRow(
          key: const Key('task_detail_date'),
          icon: RbIcons.calendar,
          label: AppTexts.detailDateLabel,
          value: Text(
            TaskLabels.shortFormDate(date, now: now),
            style: text.body.copyWith(fontWeight: FontWeight.w600),
          ),
          semanticsValue: TaskLabels.shortFormDate(date, now: now),
        ),
      if (time != null)
        _InfoRow(
          key: const Key('task_detail_time'),
          icon: RbIcons.clock,
          label: AppTexts.detailTimeLabel,
          value: Text(
            time,
            style: text.body.copyWith(fontWeight: FontWeight.w600),
          ),
          semanticsValue: time,
        ),
      _InfoRow(
        key: const Key('task_detail_priority'),
        icon: RbIcons.flag,
        label: AppTexts.priorityLabel,
        value: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              RbIcons.flag,
              size: RbSize.iconSmall,
              color: colors.priorityStrip(task.priority),
            ),
            SizedBox(width: context.rbSpace.xs),
            Flexible(
              child: Text(
                TaskLabels.priority(task.priority),
                style: text.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.primary,
                ),
              ),
            ),
          ],
        ),
        semanticsValue: TaskLabels.priority(task.priority),
      ),
      if (hasRemind)
        _InfoRow(
          key: const Key('task_detail_remind'),
          icon: RbIcons.bell,
          label: AppTexts.chipRemind,
          value: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: context.rbSpace.sm,
            runSpacing: context.rbSpace.xs,
            children: <Widget>[
              Text(
                TaskReminderOptions.chipLabel(task.reminderOffsets),
                style: text.body.copyWith(fontWeight: FontWeight.w600),
              ),
              if (isAi)
                AppChip(
                  label: AppTexts.fromAi,
                  icon: RbIcons.ai,
                  background: colors.softLavender,
                  dense: true,
                ),
            ],
          ),
          semanticsValue: TaskReminderOptions.chipLabel(task.reminderOffsets),
        ),
      if (estimate != null)
        _InfoRow(
          key: const Key('task_detail_estimate'),
          icon: RbIcons.estimate,
          label: AppTexts.chipEstimate,
          value: Text(
            TaskLabels.estimate(estimate),
            style: text.body.copyWith(fontWeight: FontWeight.w600),
          ),
          semanticsValue: TaskLabels.estimate(estimate),
        ),
      if (task.status == TaskStatus.doing)
        _InfoRow(
          key: const Key('task_detail_status'),
          icon: RbIcons.doing,
          label: AppTexts.detailStatusLabel,
          value: Text(
            TaskLabels.status(task.status),
            style: text.body.copyWith(fontWeight: FontWeight.w600),
          ),
          semanticsValue: TaskLabels.status(task.status),
        ),
    ];

    final Widget divider = Divider(
      height: RbSize.borderWidth,
      thickness: RbSize.borderWidth,
      color: colors.border,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        divider,
        for (final Widget row in rows) ...<Widget>[row, divider],
        // Tanda "Dari AI" tetap terlihat walau tugas tanpa baris Ingatkan.
        if (isAi && !hasRemind)
          Padding(
            padding: EdgeInsets.only(top: context.rbSpace.sm),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppChip(
                label: AppTexts.fromAi,
                icon: RbIcons.ai,
                background: colors.softLavender,
              ),
            ),
          ),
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
    required this.semanticsValue,
  });

  final IconData icon;
  final String label;
  final Widget value;
  final String semanticsValue;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Semantics(
      container: true,
      label: '$label: $semanticsValue',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: space.sm),
          child: Row(
            children: <Widget>[
              Icon(icon, size: RbSize.iconSmall, color: colors.textSecondary),
              SizedBox(width: space.sm),
              Text(label, style: text.small),
              SizedBox(width: space.md),
              // Nilai di kanan; pada teks 200% turun baris, tidak meluap.
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: value,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
