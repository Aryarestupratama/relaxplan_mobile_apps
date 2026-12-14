import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/progress_bar.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Tugas yang dikerjakan pada ringkasan sesi (mockup 20). Bilah progres hanya
/// tampil bila tugas punya subtugas. Tersembunyi bila tanpa tugas.
class FocusSummaryTaskCard extends ConsumerWidget {
  const FocusSummaryTaskCard({super.key, required this.taskId});

  final String? taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? id = taskId;
    final Task? task = id == null
        ? null
        : ref.watch(taskByIdProvider(id)).value;
    if (task == null) {
      return const SizedBox.shrink();
    }
    final SubtaskProgress? progress = ref.watch(subtaskProgressProvider)[id];
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final int percent = ((progress?.fraction ?? 0) * 100).round();

    return Padding(
      padding: EdgeInsets.only(top: space.md),
      child: SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              AppTexts.focusTaskLabel,
              style: text.small.copyWith(color: colors.textSecondary),
            ),
            Text(task.title, style: text.h3),
            if (progress != null) ...<Widget>[
              SizedBox(height: space.sm),
              Row(
                spacing: space.sm,
                children: <Widget>[
                  Expanded(
                    child: ProgressBar(
                      value: progress.fraction,
                      semanticsLabel: AppTexts.percentLabel(percent),
                    ),
                  ),
                  ExcludeSemantics(child: Text('$percent%', style: text.small)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
