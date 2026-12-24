import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';

/// Bagian "Catatan belajar" di Detail tugas (mockup 12): catatan yang
/// terhubung ke tugas ini (ikon, topik, tanggal di bawahnya) dan tautan
/// "+ Tambah catatan" yang membuka catatan baru dengan tugas terpilih.
class TaskDetailNotes extends ConsumerWidget {
  const TaskDetailNotes({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final List<Note> notes = (ref.watch(notesProvider).value ?? const <Note>[])
        .where((Note n) => n.taskId == taskId)
        .toList();

    return Column(
      key: const Key('task_detail_notes'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(AppTexts.detailNotesTitle, style: text.h3),
        ),
        SizedBox(height: space.sm),
        for (final Note note in notes) ...<Widget>[
          InkWell(
            key: ValueKey<String>('task_detail_note_${note.id}'),
            onTap: () => context.push(AppRoutes.notePath(note.id)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: space.xs),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: RbSize.settingsIconBox,
                      height: RbSize.settingsIconBox,
                      decoration: BoxDecoration(
                        color: colors.soft,
                        borderRadius: RbRadius.input,
                      ),
                      child: Icon(
                        RbIcons.navNotes,
                        size: RbSize.iconSmall,
                        color: colors.primary,
                      ),
                    ),
                    SizedBox(width: space.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(note.topic, style: text.body),
                          Text(
                            TaskLabels.dayMonth(note.noteDate),
                            style: text.caption.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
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
          ),
          Divider(
            height: RbSize.borderWidth,
            thickness: RbSize.borderWidth,
            color: colors.hairline,
          ),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('task_detail_add_note'),
            onPressed: () => context.push(AppRoutes.noteNewForTask(taskId)),
            icon: const Icon(RbIcons.add, size: RbSize.iconSmall),
            label: const Text(AppTexts.noteAdd),
          ),
        ),
      ],
    );
  }
}
