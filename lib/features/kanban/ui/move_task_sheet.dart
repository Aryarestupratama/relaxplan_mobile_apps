import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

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

    Widget option(int status, IconData icon, String title) {
      final bool selected = _status == status;
      final bool current = widget.task.status == status;
      return Padding(
        padding: EdgeInsets.only(bottom: space.sm),
        child: Semantics(
          inMutuallyExclusiveGroup: true,
          selected: selected,
          child: SurfaceCard(
            key: Key('move_option_$status'),
            color: selected ? colors.softLavender : null,
            borderColor: selected ? colors.primary : null,
            onTap: () => setState(() => _status = status),
            child: Row(
              children: <Widget>[
                Container(
                  padding: EdgeInsets.all(space.sm),
                  decoration: BoxDecoration(
                    color: selected ? colors.card : colors.softLavender,
                    borderRadius: BorderRadius.circular(space.sm),
                  ),
                  child: Icon(icon, size: RbSize.iconSmall),
                ),
                SizedBox(width: space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: text.h3),
                      if (current)
                        Text(AppTexts.moveCurrent, style: text.small),
                    ],
                  ),
                ),
                Icon(
                  selected ? RbIcons.ruleMet : RbIcons.radioOff,
                  color: selected ? colors.primary : colors.textMuted,
                ),
              ],
            ),
          ),
        ),
      );
    }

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
          SurfaceCard(
            color: colors.softLavender,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(widget.task.title, style: text.h3),
                SizedBox(height: space.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppChip(
                    label: cat?.name ?? AppTexts.noCategory,
                    icon: cat == null
                        ? RbIcons.uncategorized
                        : RbIcons.category(cat.iconKey),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: space.md),
          option(TaskStatus.todo, RbIcons.radioOff, AppTexts.kanbanTodoLong),
          option(TaskStatus.doing, RbIcons.play, AppTexts.kanbanDoingLong),
          option(TaskStatus.done, RbIcons.ruleMet, AppTexts.kanbanDone),
          if (_status == TaskStatus.done && subtasks.isNotEmpty)
            SurfaceCard(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(AppTexts.moveFinishSubtasks, style: text.h3),
                        Text(
                          AppTexts.moveSubtaskCount(doneCount, subtasks.length),
                          style: text.small,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    key: const Key('move_finish_subtasks'),
                    value: _finishSubtasks,
                    onChanged: (bool v) => setState(() => _finishSubtasks = v),
                  ),
                ],
              ),
            ),
          SizedBox(height: space.md),
          FilledButton(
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
          TextButton(
            key: const Key('move_cancel'),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppTexts.cancel),
          ),
          SurfaceCard(
            color: colors.surfaceAlt,
            child: Text(AppTexts.moveNote, style: text.small),
          ),
        ],
      ),
    );
  }
}
