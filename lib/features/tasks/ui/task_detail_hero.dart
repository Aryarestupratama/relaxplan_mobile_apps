import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/progress_ring.dart';

/// Panel pastel di kepala Detail tugas (mockup 15): chip kategori, judul,
/// "Bagian dari: ..." bila tugas hasil rencana AI, dan cincin progres
/// subtugas di kanan (hanya bila ada subtugas).
class TaskDetailHero extends StatelessWidget {
  const TaskDetailHero({
    super.key,
    required this.task,
    required this.category,
    required this.progress,
    required this.planTitle,
  });

  final Task task;
  final Category? category;

  /// Progres subtugas; null atau kosong menyembunyikan cincin.
  final SubtaskProgress? progress;

  /// Judul rencana induk; null menyembunyikan baris "Bagian dari".
  final String? planTitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Category? cat = category;
    final SubtaskProgress? sub = progress;
    final String? plan = planTitle;
    final bool isDone = task.status == TaskStatus.done;
    final TextStyle titleStyle = isDone
        ? text.h2.copyWith(
            decoration: TextDecoration.lineThrough,
            color: colors.textSecondary,
          )
        : text.h2;

    return Container(
      key: const Key('task_detail_hero'),
      padding: EdgeInsets.all(space.md),
      decoration: BoxDecoration(
        color: cat == null
            ? colors.surfaceAlt
            : colors.categoryBackground(cat.colorKey),
        borderRadius: RbRadius.panel,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppChip(
                  label: cat?.name ?? AppTexts.noCategory,
                  icon: cat == null
                      ? RbIcons.uncategorized
                      : RbIcons.category(cat.iconKey),
                  background: colors.card,
                  dense: true,
                ),
                SizedBox(height: space.sm),
                Semantics(
                  header: true,
                  child: Text(task.title, style: titleStyle),
                ),
                if (plan != null) ...<Widget>[
                  SizedBox(height: space.xs),
                  Text(
                    AppTexts.detailPartOf(plan),
                    key: const Key('task_detail_plan'),
                    style: text.small,
                  ),
                ],
              ],
            ),
          ),
          if (sub != null && !sub.isEmpty) ...<Widget>[
            SizedBox(width: space.md),
            ProgressRing(
              value: sub.fraction,
              percent: (sub.fraction * 100).round(),
              semanticsLabel: AppTexts.subtaskProgressLabel(
                sub.done,
                sub.total,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
