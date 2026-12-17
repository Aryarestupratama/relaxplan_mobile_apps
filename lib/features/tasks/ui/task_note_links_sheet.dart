import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_sub_sheet.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';

/// Memilih catatan belajar untuk sebuah tugas (FR-P004a). [changes] berisi
/// hanya pilihan yang diubah pengguna: ID catatan ke terhubung atau tidak.
/// [taskId] null untuk tugas baru.
Future<Map<String, bool>?> showTaskNoteLinksSheet(
  BuildContext context, {
  required String? taskId,
  required Map<String, bool> changes,
}) {
  return showTaskSubSheet<Map<String, bool>>(
    context,
    builder: (_) => _TaskNoteLinksSheet(taskId: taskId, changes: changes),
  );
}

class _TaskNoteLinksSheet extends ConsumerStatefulWidget {
  const _TaskNoteLinksSheet({required this.taskId, required this.changes});

  final String? taskId;
  final Map<String, bool> changes;

  @override
  ConsumerState<_TaskNoteLinksSheet> createState() =>
      _TaskNoteLinksSheetState();
}

class _TaskNoteLinksSheetState extends ConsumerState<_TaskNoteLinksSheet> {
  late final Map<String, bool> _changes = Map<String, bool>.of(widget.changes);

  bool _isSaved(Note note) =>
      widget.taskId != null && note.taskId == widget.taskId;

  Future<void> _toggle(Note note, bool linked) async {
    // Satu catatan hanya milik satu tugas: memindahkan perlu persetujuan.
    if (linked && note.taskId != null && !_isSaved(note)) {
      final bool move = await AppConfirmDialog.show(
        context,
        title: AppTexts.noteMoveTitle,
        message: AppTexts.noteMoveBody,
        confirmLabel: AppTexts.noteMoveConfirm,
      );
      if (!move || !mounted) {
        return;
      }
    }
    setState(() {
      if (linked == _isSaved(note)) {
        _changes.remove(note.id);
      } else {
        _changes[note.id] = linked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final List<Note>? notes = ref.watch(notesProvider).value;

    return TaskSubSheetScaffold(
      title: AppTexts.noteLinkTitle,
      hint: AppTexts.noteLinkPickerHint,
      onDone: () => Navigator.of(context).pop(_changes),
      backKey: const Key('task_note_links_back'),
      doneKey: const Key('task_note_links_done'),
      child: notes == null
          ? const Center(child: CircularProgressIndicator())
          : notes.isEmpty
          ? Text(AppTexts.noteLinkEmpty, style: text.body)
          : Column(
              children: <Widget>[
                for (final Note note in notes)
                  CheckboxListTile(
                    key: Key('task_note_link_${note.id}'),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(note.topic, style: text.body),
                    subtitle: Text(
                      TaskLabels.dayMonth(note.noteDate),
                      style: text.caption,
                    ),
                    value: _changes[note.id] ?? _isSaved(note),
                    onChanged: (value) => _toggle(note, value ?? false),
                  ),
              ],
            ),
    );
  }
}
