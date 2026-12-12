import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Tugas yang diikat ke sesi fokus (FR-P023, opsional). Bila [onPick] ada,
/// kartu dapat mengganti atau melepas tugas (layar siap mulai); tanpa itu
/// kartu hanya menampilkan tugas dan tersembunyi bila tidak ada tugas.
/// Tugas yang sudah dihapus dianggap tidak ada.
class FocusTaskCard extends ConsumerWidget {
  const FocusTaskCard({
    super.key,
    required this.taskId,
    this.onPick,
    this.onClear,
  });

  final String? taskId;
  final VoidCallback? onPick;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? id = taskId;
    final Task? task = id == null
        ? null
        : ref.watch(taskByIdProvider(id)).value;
    final VoidCallback? pick = onPick;
    final VoidCallback? clear = onClear;
    if (task == null && pick == null) {
      return const SizedBox.shrink();
    }

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(RbIcons.subtasks, color: colors.primary),
              SizedBox(width: space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      AppTexts.focusTaskLabel,
                      style: text.small.copyWith(color: colors.textSecondary),
                    ),
                    Text(
                      task?.title ?? AppTexts.focusNoTask,
                      style: text.h3,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (pick != null) ...<Widget>[
            SizedBox(height: space.sm),
            Wrap(
              spacing: space.sm,
              children: <Widget>[
                TextButton(
                  key: const Key('focus_pick_task_button'),
                  onPressed: pick,
                  child: Text(
                    task == null
                        ? AppTexts.focusPickTask
                        : AppTexts.focusChangeTask,
                  ),
                ),
                if (task != null && clear != null)
                  TextButton(
                    key: const Key('focus_clear_task_button'),
                    onPressed: clear,
                    child: const Text(AppTexts.focusRemoveTask),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
