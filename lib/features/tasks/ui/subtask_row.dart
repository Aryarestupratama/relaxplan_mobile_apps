import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';

/// Satu baris checklist subtugas: kotak centang dan nama; tekan lama nama
/// untuk menghapus.
/// Semua kontrol berarea sentuh >= 48dp dan berlabel pembaca layar.
class SubtaskRow extends StatelessWidget {
  const SubtaskRow({
    super.key,
    required this.subtask,
    required this.onToggle,
    required this.onDelete,
  });

  final Subtask subtask;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final bool done = subtask.done;
    final TextStyle style = done
        ? text.small.copyWith(
            decoration: TextDecoration.lineThrough,
            color: colors.textSecondary,
          )
        : text.small.copyWith(color: colors.text);

    return Row(
      children: <Widget>[
        TaskCheckbox(
          checked: done,
          label: done
              ? AppTexts.markNotDone(subtask.title)
              : AppTexts.markDone(subtask.title),
          onChanged: onToggle,
        ),
        SizedBox(width: context.rbSpace.sm),
        Expanded(
          child: Semantics(
            onLongPressHint: AppTexts.deleteSubtask(subtask.title),
            child: InkWell(
              onLongPress: onDelete,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: RbSize.touchTarget,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(subtask.title, style: style),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
