import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Sheet "Detail tugas" di layar timer berjalan (mockup 24): tenggat dan
/// jumlah subtugas, daftar subtugas yang bisa dicentang, dan kalimat
/// penyemangat. Sesi tetap berjalan di belakangnya.
abstract final class FocusTaskDetailSheet {
  static Future<void> show(BuildContext context, {required String taskId}) {
    return AppBottomSheet.show<void>(
      context,
      title: AppTexts.focusDetailTask,
      builder: (BuildContext sheetContext) => _Body(taskId: taskId),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Task? task = ref.watch(taskByIdProvider(taskId)).value;
    final List<Subtask> subtasks =
        ref.watch(subtasksOfTaskProvider(taskId)).value ?? const <Subtask>[];
    if (task == null) {
      return const SizedBox.shrink();
    }
    final String? dueDate = task.dueDate;
    final String meta = AppTexts.focusDetailMeta(
      due: dueDate == null ? null : TaskLabels.dayShort(dueDate),
      subtasks: subtasks.length,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (meta.isNotEmpty)
          Row(
            children: <Widget>[
              ExcludeSemantics(
                child: Icon(
                  RbIcons.clock,
                  size: RbSize.iconTiny,
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(width: space.xs),
              Flexible(
                child: Text(
                  meta,
                  style: text.small.copyWith(color: colors.textSecondary),
                ),
              ),
            ],
          ),
        SizedBox(height: space.sm),
        for (final Subtask subtask in subtasks) ...<Widget>[
          Divider(
            height: RbSize.borderWidth,
            thickness: RbSize.borderWidth,
            color: colors.hairline,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: space.xs),
            child: Row(
              children: <Widget>[
                TaskCheckbox(
                  checked: subtask.done,
                  label: AppTexts.focusSubtaskToggle(subtask.title),
                  onChanged: () async {
                    final bool ok = await ref
                        .read(subtaskActionsProvider)
                        .setDone(subtask.id, done: !subtask.done);
                    if (!ok && context.mounted) {
                      Snack.show(context, AppTexts.errorGeneric);
                    }
                  },
                ),
                SizedBox(width: space.sm),
                Expanded(
                  child: Text(
                    subtask.title,
                    style: subtask.done
                        ? text.body.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: colors.textSecondary,
                          )
                        : text.body,
                  ),
                ),
              ],
            ),
          ),
        ],
        SizedBox(height: space.md),
        Text(
          AppTexts.focusDetailEncourage,
          style: text.small.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}
