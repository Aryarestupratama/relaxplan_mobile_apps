import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/schedule/state/day_agenda.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Satu blok waktu pada timeline hari (SCR-P24, FR-P021): jam mulai di
/// kolom kiri, lalu kartu berlatar pastel kategori dengan kotak centang,
/// judul, rentang jam, kategori, dan label "Dari AI" bila hasil AI. Makna
/// tidak bergantung pada warna: selalu ada ikon dan teks (RULE-P052).
class TimelineBlockRow extends StatelessWidget {
  const TimelineBlockRow({
    super.key,
    required this.block,
    required this.category,
    required this.onOpen,
    required this.onToggleDone,
  });

  final TimeBlock block;

  /// Kategori tugas; null menampilkan "Tanpa kategori".
  final Category? category;
  final VoidCallback onOpen;
  final VoidCallback onToggleDone;

  /// Rentang jam, mis. "09.00 - 10.30" (hanya jam mulai bila tanpa selesai).
  String get rangeText {
    final String start = TaskLabels.time(block.start);
    final String? end = block.end;
    return end == null ? start : '$start - ${TaskLabels.time(end)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Task task = block.task;
    final Category? cat = category;
    final bool isDone = task.status == TaskStatus.done;
    final TextStyle titleStyle = isDone
        ? text.h3.copyWith(
            decoration: TextDecoration.lineThrough,
            color: colors.textSecondary,
          )
        : text.h3;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Jam mulai hanya penanda visual; rentang lengkap ada di kartu.
        ExcludeSemantics(
          child: SizedBox(
            width: RbSize.timelineTimeColumn,
            child: Padding(
              padding: EdgeInsets.only(top: space.md, right: space.sm),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  TaskLabels.time(block.start),
                  style: text.small.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: SurfaceCard(
            color: cat == null ? null : colors.categoryBackground(cat.colorKey),
            onTap: onOpen,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle,
                      ),
                      SizedBox(height: space.xs),
                      Wrap(
                        spacing: space.sm,
                        runSpacing: space.sm,
                        children: <Widget>[
                          AppChip(
                            label: rangeText,
                            icon: RbIcons.clock,
                            background: colors.card,
                          ),
                          if (cat != null)
                            AppChip(
                              label: cat.name,
                              icon: RbIcons.category(cat.iconKey),
                              background: colors.card,
                            )
                          else
                            AppChip(
                              label: AppTexts.noCategory,
                              icon: RbIcons.uncategorized,
                              background: colors.card,
                            ),
                          if (task.source == TaskSource.ai)
                            AppChip(
                              label: AppTexts.fromAi,
                              icon: RbIcons.ai,
                              background: colors.card,
                            ),
                          if (task.status == TaskStatus.doing)
                            AppChip(
                              label: TaskLabels.status(task.status),
                              icon: RbIcons.doing,
                              background: colors.card,
                            ),
                          if (isDone)
                            AppChip(
                              label: AppTexts.statusDone,
                              icon: RbIcons.check,
                              background: colors.card,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
