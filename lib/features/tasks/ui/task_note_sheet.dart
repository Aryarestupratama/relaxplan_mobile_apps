import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/tasks/ui/task_note_links_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_sub_sheet.dart';

/// Hasil sub-sheet Catatan. [noteLinks] hanya berisi tautan catatan belajar
/// yang diubah (lihat [showTaskNoteLinksSheet]).
class TaskNoteResult {
  const TaskNoteResult(this.text, this.noteLinks);

  final String text;
  final Map<String, bool> noteLinks;
}

/// Sub-sheet Catatan (mockup 10): teks biasa maksimal 2.000 karakter dan
/// tautan catatan belajar (FR-P004a). Tanpa toolbar format (OQ-P87).
Future<TaskNoteResult?> showTaskNoteSheet(
  BuildContext context, {
  required String initial,
  String? taskId,
  Map<String, bool> noteLinks = const <String, bool>{},
}) {
  return showTaskSubSheet<TaskNoteResult>(
    context,
    builder: (_) => _TaskNoteSheet(
      initial: initial,
      taskId: taskId,
      noteLinks: noteLinks,
    ),
  );
}

class _TaskNoteSheet extends StatefulWidget {
  const _TaskNoteSheet({
    required this.initial,
    required this.taskId,
    required this.noteLinks,
  });

  final String initial;
  final String? taskId;
  final Map<String, bool> noteLinks;

  @override
  State<_TaskNoteSheet> createState() => _TaskNoteSheetState();
}

class _TaskNoteSheetState extends State<_TaskNoteSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  late Map<String, bool> _noteLinks = widget.noteLinks;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(
    context,
  ).pop(TaskNoteResult(_controller.text, _noteLinks));

  Future<void> _openLinks() async {
    final Map<String, bool>? result = await showTaskNoteLinksSheet(
      context,
      taskId: widget.taskId,
      changes: _noteLinks,
    );
    if (result != null && mounted) {
      setState(() => _noteLinks = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final space = context.rbSpace;

    return TaskSubSheetScaffold(
      title: AppTexts.noteSheetTitle,
      hint: AppTexts.noteSheetHint,
      onDone: _done,
      backKey: const Key('task_note_back'),
      doneKey: const Key('task_note_done'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(AppTexts.noteSheetLabel, style: text.button),
          SizedBox(height: space.xs),
          TextField(
            key: const Key('task_note_field'),
            controller: _controller,
            minLines: 5,
            maxLines: 8,
            keyboardType: TextInputType.multiline,
            maxLength: AppConstants.fallbackDescriptionMaxChars,
            buildCounter:
                (
                  _, {
                  required int currentLength,
                  required bool isFocused,
                  required int? maxLength,
                }) => Text(
                  AppTexts.noteCounter(currentLength, maxLength ?? 0),
                  style: text.caption,
                ),
            decoration: const InputDecoration(
              hintText: AppTexts.noteSheetFieldHint,
            ),
          ),
          SizedBox(height: space.md),
          OutlinedButton.icon(
            key: const Key('task_note_link_notes'),
            onPressed: _openLinks,
            icon: const Icon(RbIcons.noteLink),
            label: const Text(AppTexts.noteLinkTitle),
          ),
        ],
      ),
    );
  }
}
