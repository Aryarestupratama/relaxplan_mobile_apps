import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';

/// Kepala Detail tugas (mockup 12): titik dan nama kategori, tanda "Dari AI",
/// judul besar, dan "Bagian dari: ..." satu baris. Tanpa panel
/// berwarna dan tanpa cincin progres; hitungan subtugas ada di judul bagian
/// Subtugas.
class TaskDetailHero extends StatelessWidget {
  const TaskDetailHero({
    super.key,
    required this.task,
    required this.category,
    required this.planTitle,
  });

  final Task task;
  final Category? category;

  /// Judul rencana induk; null menyembunyikan baris "Bagian dari".
  final String? planTitle;

  static const double _dotSize = 8;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Category? cat = category;
    final String? plan = planTitle;
    final bool isDone = task.status == TaskStatus.done;
    final TextStyle titleStyle = isDone
        ? text.h2.copyWith(
            decoration: TextDecoration.lineThrough,
            color: colors.textSecondary,
          )
        : text.h2;

    return Column(
      key: const Key('task_detail_hero'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: space.md,
          runSpacing: space.xs,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ExcludeSemantics(
                  child: Container(
                    width: _dotSize,
                    height: _dotSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: cat == null
                          ? colors.textMuted
                          : colors.categoryDot(cat.colorKey),
                    ),
                  ),
                ),
                SizedBox(width: space.sm),
                Flexible(
                  child: Text(
                    cat?.name ?? AppTexts.noCategory,
                    style: text.small,
                  ),
                ),
              ],
            ),
            if (task.source == TaskSource.ai)
              AppChip(
                label: AppTexts.fromAi,
                icon: RbIcons.ai,
                background: colors.soft,
                dense: true,
              ),
          ],
        ),
        SizedBox(height: space.sm),
        Semantics(header: true, child: Text(task.title, style: titleStyle)),
        if (plan != null) ...<Widget>[
          SizedBox(height: space.xs),
          Text(
            AppTexts.detailPartOf(plan),
            key: const Key('task_detail_plan'),
            style: text.small,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}
