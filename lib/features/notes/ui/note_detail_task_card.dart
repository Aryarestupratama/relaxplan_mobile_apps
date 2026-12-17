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
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu "Terhubung ke tugas" di Detail catatan (mockup 34): judul tugas,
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

    return Semantics(
      button: true,
      label: '${AppTexts.noteDetailLinked}, ${task.title}',
      excludeSemantics: true,
      onTap: () => context.push(AppRoutes.taskDetailPath(task.id)),
      child: SurfaceCard(
        key: const Key('note_detail_task_card'),
        onTap: () => context.push(AppRoutes.taskDetailPath(task.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              AppTexts.noteDetailLinked.toUpperCase(),
              style: text.caption.copyWith(
                color: colors.textSecondary,
                letterSpacing: 0.8,
              ),
            ),
            SizedBox(height: space.xs),
            Row(
              children: <Widget>[
                Expanded(child: Text(task.title, style: text.h3)),
                SizedBox(width: space.sm),
                Icon(
                  RbIcons.chevronRight,
                  size: RbSize.iconSmall,
                  color: colors.textSecondary,
                ),
              ],
            ),
            if (showProgress) ...<Widget>[
              SizedBox(height: space.sm),
              ProgressBar(
                value: progress.fraction,
                semanticsLabel: AppTexts.subtaskProgressLabel(
                  progress.done,
                  progress.total,
                ),
              ),
              SizedBox(height: space.xs),
              Text(
                AppTexts.noteDetailPercent((progress.fraction * 100).round()),
                key: const Key('note_detail_percent'),
                style: text.caption.copyWith(color: colors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
