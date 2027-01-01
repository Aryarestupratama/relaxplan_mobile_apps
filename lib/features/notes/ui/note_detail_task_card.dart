import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/progress_bar.dart';

/// Baris "Terhubung ke tugas" di Detail catatan (mockup 34): judul tugas,
/// panah, dan bilah progres subtugas dengan persen bila tugas punya
/// subtugas. Mengetuknya membuka Detail tugas.
class NoteDetailTaskCard extends ConsumerWidget {
  const NoteDetailTaskCard({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final SubtaskProgress? progress = ref.watch(
      subtaskProgressProvider,
    )[task.id];
    final bool showProgress = progress != null && !progress.isEmpty;

    void open() => context.push(AppRoutes.taskDetailPath(task.id));

    return Semantics(
      button: true,
      label: <String>[
        AppTexts.noteDetailLinked,
        task.title,
        if (showProgress)
          AppTexts.subtaskProgressLabel(progress.done, progress.total),
      ].join(', '),
      excludeSemantics: true,
      onTap: open,
      child: InkWell(
        key: const Key('note_detail_task_card'),
        onTap: open,
        child: Padding(
          padding: EdgeInsets.all(space.lg),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      AppTexts.noteDetailLinked,
                      style: text.caption.copyWith(color: colors.textSecondary),
                    ),
                    Text(
                      task.title,
                      style: text.small.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (showProgress) ...<Widget>[
                SizedBox(width: space.sm),
                SizedBox(
                  width: RbSize.categoryTileIconCircle * 2,
                  child: ProgressBar(
                    value: progress.fraction,
                    semanticsLabel: AppTexts.subtaskProgressLabel(
                      progress.done,
                      progress.total,
                    ),
                  ),
                ),
                SizedBox(width: space.sm),
                Text(
                  AppTexts.noteDetailPercent((progress.fraction * 100).round()),
                  key: const Key('note_detail_percent'),
                  style: text.caption,
                ),
              ],
              SizedBox(width: space.sm),
              Icon(
                RbIcons.chevronRight,
                size: RbSize.iconSmall,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
