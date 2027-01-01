import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Sheet "Detail tugas" di layar timer berjalan (mockup 24): tenggat dan
/// jumlah subtugas serta daftar subtugas yang bisa dicentang. Tanpa lapisan
/// gelap supaya cincin kecil di atasnya tetap terbaca; sesi tetap berjalan.
abstract final class FocusTaskDetailSheet {
  static Future<void> show(BuildContext context, {required String taskId}) {
    final double height = MediaQuery.sizeOf(context).height;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      barrierColor: Colors.transparent,
      elevation: 8,
      constraints: BoxConstraints(
        minHeight: height * 0.45,
        maxHeight: height * 0.6,
      ),
      // Pengurangan gerak: sheet langsung tampil (RULE-P055).
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (BuildContext sheetContext) => _Frame(taskId: taskId),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(left: space.screenPadding, right: space.sm),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    AppTexts.focusDetailTask,
                    style: context.rbText.h3,
                  ),
                ),
              ),
              IconButton(
                key: const Key('focus_detail_close_button'),
                tooltip: AppTexts.close,
                constraints: const BoxConstraints(
                  minWidth: RbSize.touchTarget,
                  minHeight: RbSize.touchTarget,
                ),
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(RbIcons.expand, color: context.rbColors.primary),
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              space.screenPadding,
              0,
              space.screenPadding,
              space.screenPadding,
            ),
            child: _Body(taskId: taskId),
          ),
        ),
      ],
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
        SizedBox(height: space.md),
        if (subtasks.isNotEmpty)
          Material(
            color: colors.surfaceAlt,
            borderRadius: RbRadius.group,
            child: Padding(
              padding: EdgeInsets.all(space.xs),
              child: Column(
                children: <Widget>[
                  for (final Subtask subtask in subtasks)
                    Row(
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
                        SizedBox(width: space.xs),
                        Expanded(
                          child: Text(
                            subtask.title,
                            style: subtask.done
                                ? text.small.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                    color: colors.textSecondary,
                                  )
                                : text.small.copyWith(color: colors.text),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
