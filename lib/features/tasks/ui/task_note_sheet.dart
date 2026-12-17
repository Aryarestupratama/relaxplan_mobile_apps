import 'package:flutter/material.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/features/tasks/ui/task_sub_sheet.dart';

/// Sub-sheet Catatan (mockup 10). Mengembalikan isi catatan terakhir (boleh
/// kosong). Toolbar format, hitung 0/500, dan "Hubungkan ke catatan belajar"
/// ada di mockup tetapi belum di PRD (TASK-P104, OQ-P87).
Future<String?> showTaskNoteSheet(
  BuildContext context, {
  required String initial,
}) {
  return showTaskSubSheet<String>(
    context,
    builder: (_) => _TaskNoteSheet(initial: initial),
  );
}

class _TaskNoteSheet extends StatefulWidget {
  const _TaskNoteSheet({required this.initial});

  final String initial;

  @override
  State<_TaskNoteSheet> createState() => _TaskNoteSheetState();
}

class _TaskNoteSheetState extends State<_TaskNoteSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(_controller.text);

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
            buildCounter: (
              _, {
              required int currentLength,
              required bool isFocused,
              required int? maxLength,
            }) => null,
            decoration: const InputDecoration(
              hintText: AppTexts.noteSheetFieldHint,
            ),
          ),
        ],
      ),
    );
  }
}
