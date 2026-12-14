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
/// dengan chip kategori dan tombol putar di baris atas, judul, lalu bilah
/// progres subtugas dengan persentase bila ada (mockup B). Mengetuk kartu
/// membuka Detail tugas; tombol putar membuka Fokus untuk tugas itu.
class InProgressCarousel extends StatelessWidget {
  const InProgressCarousel({
    super.key,
    required this.tasks,
    required this.categories,
    required this.progress,
    required this.onOpen,
    required this.onStartFocus,
  });

  final List<Task> tasks;
  final Map<String, Category> categories;
  final Map<String, SubtaskProgress> progress;
  final void Function(Task task) onOpen;

  /// Tombol putar di kartu: membuka Fokus untuk tugas itu (SCR-P27).
  final void Function(Task task) onStartFocus;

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
                    onStartFocus: () => onStartFocus(task),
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
    required this.onStartFocus,
  });

  final Task task;
  final Category? category;
  final SubtaskProgress? progress;
  final VoidCallback onOpen;
  final VoidCallback onStartFocus;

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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AppChip(
                        label: cat?.name ?? AppTexts.noCategory,
                        icon: cat == null
                            ? RbIcons.uncategorized
                            : RbIcons.category(cat.iconKey),
                        background: colors.card,
                      ),
                    ),
                  ),
                  SizedBox(width: space.sm),
                  _PlayButton(
                    label: AppTexts.focusStartFor(task.title),
                    onTap: onStartFocus,
                  ),
                ],
              ),
              SizedBox(height: space.sm),
              Text(
                task.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.h3,
              ),
            ],
          ),
          if (sub != null && !sub.isEmpty) ...<Widget>[
            SizedBox(height: space.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: ProgressBar(
                    value: sub.fraction,
                    semanticsLabel: AppTexts.subtaskProgressLabel(
                      sub.done,
                      sub.total,
                    ),
                  ),
                ),
                SizedBox(width: space.sm),
                ExcludeSemantics(
                  child: Text(
                    AppTexts.percentLabel((sub.fraction * 100).round()),
                    style: text.small.copyWith(color: colors.primary),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Tombol putar bulat di kartu "Sedang dikerjakan": lingkaran putih 40dp,
/// area sentuh 48dp. Berdiri sendiri di atas kartu yang juga dapat diketuk.
class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        button: true,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: InkResponse(
          key: const Key('in_progress_play'),
          onTap: onTap,
          radius: RbSize.touchTarget / 2,
          child: SizedBox(
            width: RbSize.touchTarget,
            height: RbSize.touchTarget,
            child: Center(
              child: Container(
                width: RbSize.circleButton,
                height: RbSize.circleButton,
                decoration: BoxDecoration(
                  color: colors.card,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  RbIcons.play,
                  size: RbSize.iconSmall,
                  color: colors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
