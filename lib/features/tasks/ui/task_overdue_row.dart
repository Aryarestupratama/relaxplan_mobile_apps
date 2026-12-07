import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';

/// Penanda tugas terlambat: ikon jam, teks `warning`, dan tautan "Geser
/// jadwal?" (bukan merah; RULE-P052). Tidak menampilkan apa pun bila tugas
/// tidak terlambat.
class TaskOverdueRow extends StatelessWidget {
  const TaskOverdueRow({
    super.key,
    required this.task,
    required this.clock,
    required this.now,
    required this.onReschedule,
  });

  final Task task;
  final DayClock clock;
  final DateTime now;
  final VoidCallback onReschedule;

  @override
  Widget build(BuildContext context) {
    final String? overdueText = TaskLabels.taskOverdue(
      task,
      clock: clock,
      now: now,
    );
    final String? dueDate = task.dueDate;
    if (overdueText == null || dueDate == null) {
      return const SizedBox.shrink();
    }

    final colors = context.rbColors;
    final String dueLabel = TaskLabels.due(
      dueDate: dueDate,
      dueTime: task.dueTime,
      clock: clock,
      now: now,
    );
    final style = context.rbText.small.copyWith(
      color: colors.warning,
      fontWeight: FontWeight.w700,
    );

    return Padding(
      padding: EdgeInsets.only(top: context.rbSpace.xs),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: context.rbSpace.sm,
        children: <Widget>[
          Icon(RbIcons.clock, size: RbSize.iconSmall, color: colors.warning),
          Text('$overdueText · $dueLabel', style: style),
          TextButton(
            onPressed: onReschedule,
            child: const Text(AppTexts.rescheduleLink),
          ),
        ],
      ),
    );
  }
}
