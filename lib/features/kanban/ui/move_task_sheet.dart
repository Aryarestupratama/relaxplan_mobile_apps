import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Hasil sheet "Pindahkan tugas": status tujuan dan apakah semua subtugas
/// ikut ditandai selesai.
typedef MoveChoice = ({int status, bool finishSubtasks});

/// Alternatif aksesibel untuk seret kartu (mockup Pindahkan Tugas).
/// Null bila dibatalkan atau status tidak berubah.
Future<MoveChoice?> showMoveTaskSheet(
  BuildContext context, {
  required Task task,
  Category? category,
}) {
  return AppBottomSheet.show<MoveChoice>(
    context,
    title: AppTexts.moveTaskTitle,
    builder: (_) => _MoveBody(task: task, category: category),
  );
}

class _MoveBody extends ConsumerStatefulWidget {
  const _MoveBody({required this.task, required this.category});

  final Task task;
  final Category? category;

  @override
  ConsumerState<_MoveBody> createState() => _MoveBodyState();
}

class _MoveBodyState extends ConsumerState<_MoveBody> {
  late int _status = widget.task.status;
  bool _finishSubtasks = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final text = context.rbText;
    final List<Subtask> subtasks =
        ref.watch(subtasksOfTaskProvider(widget.task.id)).value ?? <Subtask>[];
    final int doneCount = subtasks.where((Subtask s) => s.done).length;
    final bool changed = _status != widget.task.status;
    final Category? cat = widget.category;
    final TextStyle label = text.small.copyWith(
      color: colors.text,
      fontWeight: FontWeight.w600,
    );

    Widget option(int status, String title) {
      final bool selected = _status == status;
      final bool current = widget.task.status == status;
      return Semantics(
        button: true,
        inMutuallyExclusiveGroup: true,
        selected: selected,
        child: Material(
          key: Key('move_option_$status'),
          color: selected ? colors.soft : colors.surfaceAlt,
          child: InkWell(
            onTap: () => setState(() => _status = status),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: space.md,
                  vertical: space.sm,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(title, style: label),
                          if (current)
                            Text(AppTexts.moveCurrent, style: text.caption),
                        ],
                      ),
                    ),
                    if (selected)
                      Icon(
                        RbIcons.check,
                        size: RbSize.iconSmall,
                        color: colors.primary,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final Widget line = Divider(height: 1, color: colors.border);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.sm,
        space.screenPadding,
        space.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: space.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(widget.task.title, style: label),
              if (cat != null) ...<Widget>[
                Container(
                  width: RbSize.categoryDot,
                  height: RbSize.categoryDot,
                  decoration: BoxDecoration(
                    color: colors.categoryDot(cat.colorKey),
                    shape: BoxShape.circle,
                  ),
                ),
                Text(cat.name, style: text.caption),
              ],
            ],
          ),
          SizedBox(height: space.md),
          ClipRRect(
            borderRadius: RbRadius.card,
            child: Column(
              children: <Widget>[
                option(TaskStatus.todo, AppTexts.kanbanTodoLong),
                line,
                option(TaskStatus.doing, AppTexts.kanbanDoingLong),
                line,
                option(TaskStatus.done, AppTexts.kanbanDone),
              ],
            ),
          ),
          if (_status == TaskStatus.done && subtasks.isNotEmpty) ...<Widget>[
            SizedBox(height: space.sm),
            Material(
              color: colors.surfaceAlt,
              borderRadius: RbRadius.card,
              clipBehavior: Clip.antiAlias,
              child: CheckboxListTile(
                key: const Key('move_finish_subtasks'),
                contentPadding: EdgeInsets.symmetric(horizontal: space.xs),
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: colors.primary,
                value: _finishSubtasks,
                onChanged: (bool? v) =>
                    setState(() => _finishSubtasks = v ?? false),
                title: Text(AppTexts.moveFinishSubtasks, style: label),
                subtitle: Text(
                  AppTexts.moveSubtaskCount(doneCount, subtasks.length),
                  style: text.caption,
                ),
              ),
            ),
          ],
          SizedBox(height: space.lg),
          TapShrink(
            child: FilledButton(
              key: const Key('move_confirm'),
              onPressed: () => Navigator.of(context).pop(
                changed
                    ? (
                        status: _status,
                        finishSubtasks:
                            _status == TaskStatus.done && _finishSubtasks,
                      )
                    : null,
              ),
              child: const Text(AppTexts.moveConfirm),
            ),
          ),
          TextButton(
            key: const Key('move_cancel'),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppTexts.cancel),
          ),
        ],
      ),
    );
  }
}
