import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu tugas (CMP-P03): kotak centang, judul maksimal 2 baris, dan baris
/// meta (kategori, prioritas, tenggat, estimasi, status). Tugas terlambat
/// ditandai dengan ikon, teks `warning`, dan tautan "Geser jadwal?" (bukan
/// merah; RULE-P052).
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.category,
    required this.clock,
    required this.now,
    required this.onToggleDone,
    required this.onOpen,
    required this.onReschedule,
  });

  final Task task;

  /// Kategori tugas; null menampilkan "Tanpa kategori".
  final Category? category;
  final DayClock clock;
  final DateTime now;
  final VoidCallback onToggleDone;
  final VoidCallback onOpen;
  final VoidCallback onReschedule;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool isDone = task.status == TaskStatus.done;
    final String? dueDate = task.dueDate;
    final String? dueTime = task.dueTime;
    final int? estimate = task.estimateMinutes;
    final Category? cat = category;
    final String? overdueText = (!isDone && dueDate != null)
        ? TaskLabels.overdue(
            dueDate: dueDate,
            dueTime: dueTime,
            clock: clock,
            now: now,
          )
        : null;

    final TextStyle titleStyle = isDone
        ? text.h3.copyWith(
            decoration: TextDecoration.lineThrough,
            color: colors.textSecondary,
          )
        : text.h3;

    return SurfaceCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              TaskCheckbox(
                checked: isDone,
                label: isDone
                    ? AppTexts.markNotDone(task.title)
                    : AppTexts.markDone(task.title),
                onChanged: onToggleDone,
              ),
              SizedBox(width: space.sm),
              Expanded(
                child: Text(
                  task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(left: RbSize.touchTarget + space.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: space.sm,
                  runSpacing: space.sm,
                  children: <Widget>[
                    if (cat != null)
                      AppChip(
                        label: cat.name,
                        icon: RbIcons.category(cat.iconKey),
                        background: colors.categoryBackground(cat.colorKey),
                      )
                    else
                      const AppChip(
                        label: AppTexts.noCategory,
                        icon: RbIcons.uncategorized,
                      ),
                    AppChip(
                      label: TaskLabels.priority(task.priority),
                      icon: RbIcons.flag,
                      background: task.priority == TaskPriority.high
                          ? colors.softLavender
                          : colors.surfaceAlt,
                    ),
                    if (task.status == TaskStatus.doing)
                      AppChip(
                        label: TaskLabels.status(task.status),
                        icon: RbIcons.doing,
                        background: colors.softLavender,
                      ),
                    if (dueDate != null && overdueText == null)
                      AppChip(
                        label: TaskLabels.due(
                          dueDate: dueDate,
                          dueTime: dueTime,
                          clock: clock,
                          now: now,
                        ),
                        icon: RbIcons.clock,
                      ),
                    if (estimate != null)
                      AppChip(
                        label: TaskLabels.estimate(estimate),
                        icon: RbIcons.estimate,
                      ),
                  ],
                ),
                if (overdueText != null && dueDate != null)
                  _OverdueRow(
                    text: overdueText,
                    dueLabel: TaskLabels.due(
                      dueDate: dueDate,
                      dueTime: dueTime,
                      clock: clock,
                      now: now,
                    ),
                    onReschedule: onReschedule,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverdueRow extends StatelessWidget {
  const _OverdueRow({
    required this.text,
    required this.dueLabel,
    required this.onReschedule,
  });

  final String text;
  final String dueLabel;
  final VoidCallback onReschedule;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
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
          Text('$text · $dueLabel', style: style),
          TextButton(
            onPressed: onReschedule,
            child: const Text(AppTexts.rescheduleLink),
          ),
        ],
      ),
    );
  }
}
