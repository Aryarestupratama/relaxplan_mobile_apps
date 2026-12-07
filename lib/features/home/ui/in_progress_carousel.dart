import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/progress_bar.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Carousel horizontal "Sedang dikerjakan": kartu pastel menurut kategori
/// dengan judul, kategori, dan bilah progres subtugas bila ada. Mengetuk
/// kartu membuka Detail tugas.
class InProgressCarousel extends StatelessWidget {
  const InProgressCarousel({
    super.key,
    required this.tasks,
    required this.categories,
    required this.progress,
    required this.onOpen,
  });

  final List<Task> tasks;
  final Map<String, Category> categories;
  final Map<String, SubtaskProgress> progress;
  final void Function(Task task) onOpen;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final Task task in tasks)
              Padding(
                padding: EdgeInsets.only(right: space.cardGap),
                child: SizedBox(
                  width: RbSize.inProgressCardWidth,
                  child: _InProgressCard(
                    task: task,
                    category: _categoryOf(task),
                    progress: progress[task.id],
                    onOpen: () => onOpen(task),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Category? _categoryOf(Task task) {
    final String? categoryId = task.categoryId;
    return categoryId == null ? null : categories[categoryId];
  }
}

class _InProgressCard extends StatelessWidget {
  const _InProgressCard({
    required this.task,
    required this.category,
    required this.progress,
    required this.onOpen,
  });

  final Task task;
  final Category? category;
  final SubtaskProgress? progress;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Category? cat = category;
    final SubtaskProgress? sub = progress;

    return SurfaceCard(
      color: cat == null
          ? colors.softLavender
          : colors.categoryBackground(cat.colorKey),
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                task.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.h3,
              ),
              SizedBox(height: space.sm),
              AppChip(
                label: cat?.name ?? AppTexts.noCategory,
                icon: cat == null
                    ? RbIcons.uncategorized
                    : RbIcons.category(cat.iconKey),
                background: colors.card,
              ),
            ],
          ),
          if (sub != null && !sub.isEmpty) ...<Widget>[
            SizedBox(height: space.md),
            ProgressBar(
              value: sub.fraction,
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
