import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';

/// Sheet pemilih tugas untuk sesi fokus: daftar tugas yang belum selesai.
/// ID tugas terpilih dikembalikan lewat `Navigator.pop`.
abstract final class FocusTaskPicker {
  static Future<String?> show(BuildContext context) {
    return AppBottomSheet.show<String>(
      context,
      title: AppTexts.focusPickTask,
      builder: (sheetContext) => const _PickerBody(),
    );
  }
}

class _PickerBody extends ConsumerWidget {
  const _PickerBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.rbSpace;
    final text = context.rbText;
    final colors = context.rbColors;
    final List<Task> open = <Task>[
      for (final Task task in ref.watch(tasksProvider).value ?? const <Task>[])
        if (task.status != TaskStatus.done) task,
    ];

    if (open.isEmpty) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          space.screenPadding,
          0,
          space.screenPadding,
          space.xl,
        ),
        child: Text(
          AppTexts.focusPickTaskEmpty,
          style: text.body.copyWith(color: colors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        0,
        space.screenPadding,
        space.xl,
      ),
      itemCount: open.length,
      itemBuilder: (BuildContext context, int index) {
        final Task task = open[index];
        return ListTile(
          key: Key('focus_pick_${task.id}'),
          contentPadding: EdgeInsets.zero,
          minTileHeight: RbSize.touchTarget,
          title: Text(
            task.title,
            style: text.body,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => Navigator.of(context).pop(task.id),
        );
      },
    );
  }
}
