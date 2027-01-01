import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/attachments/data/attachment_staging.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/attachments/ui/attachment_labels.dart';
import 'package:relaxplan/features/attachments/ui/task_attachments_sheet.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_note_links_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_sub_sheet.dart';

/// Hasil sub-sheet Catatan. [noteLinks] hanya berisi tautan catatan belajar
/// yang diubah (lihat [showTaskNoteLinksSheet]).
class TaskNoteResult {
  const TaskNoteResult(this.text, this.noteLinks, this.attachments);

  final String text;
  final Map<String, bool> noteLinks;
  final AttachmentSelection attachments;
}

/// Sub-sheet Catatan (mockup 10): teks biasa maksimal 2.000 karakter dan
/// tautan catatan belajar (FR-P004a). Tanpa toolbar format (OQ-P87).
Future<TaskNoteResult?> showTaskNoteSheet(
  BuildContext context, {
  required String initial,
  String? taskId,
  Map<String, bool> noteLinks = const <String, bool>{},
  List<Attachment> savedAttachments = const <Attachment>[],
  AttachmentSelection attachments = const AttachmentSelection(),
}) {
  return showTaskSubSheet<TaskNoteResult>(
    context,
    builder: (_) => _TaskNoteSheet(
      initial: initial,
      taskId: taskId,
      noteLinks: noteLinks,
      savedAttachments: savedAttachments,
      attachments: attachments,
    ),
  );
}

class _TaskNoteSheet extends ConsumerStatefulWidget {
  const _TaskNoteSheet({
    required this.initial,
    required this.taskId,
    required this.noteLinks,
    required this.savedAttachments,
    required this.attachments,
  });

  final String initial;
  final String? taskId;
  final Map<String, bool> noteLinks;
  final List<Attachment> savedAttachments;
  final AttachmentSelection attachments;

  @override
  ConsumerState<_TaskNoteSheet> createState() => _TaskNoteSheetState();
}

class _TaskNoteSheetState extends ConsumerState<_TaskNoteSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  late Map<String, bool> _noteLinks = widget.noteLinks;

  late AttachmentSelection _attachments = widget.attachments;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() =>
      Navigator.of(context)
          .pop(TaskNoteResult(_controller.text, _noteLinks, _attachments));

  Future<void> _openAttachments() async {
    final AttachmentSelection? result = await showTaskAttachmentsSheet(
      context,
      existing: widget.savedAttachments,
      selection: _attachments,
      ownerType: AttachmentOwner.task,
      ownerId: widget.taskId,
    );
    if (result != null && mounted) {
      setState(() => _attachments = result);
    }
  }

  void _setFiles({List<StagedAttachment>? staged, Set<String>? removedIds}) {
    setState(() {
      _attachments = AttachmentSelection(
        staged: staged ?? _attachments.staged,
        removedIds: removedIds ?? _attachments.removedIds,
        stagedLinks: _attachments.stagedLinks,
        removedLinkIds: _attachments.removedLinkIds,
      );
    });
  }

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
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final List<Note> notes = ref.watch(notesProvider).value ?? const <Note>[];
    // Pilihan yang belum disimpan menimpa tautan tersimpan.
    final String linked = <String>[
      for (final Note n in notes)
        if (_noteLinks[n.id] ??
            (widget.taskId != null && n.taskId == widget.taskId))
          n.topic,
    ].join(', ');

    return TaskSubSheetScaffold(
      title: AppTexts.noteSheetTitle,
      onDone: _done,
      backKey: const Key('task_note_back'),
      doneKey: const Key('task_note_done'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceAlt,
              borderRadius: RbRadius.card,
            ),
            child: Padding(
              padding: EdgeInsets.all(space.md),
              child: TextField(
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
                style: text.small.copyWith(color: colors.text),
                decoration: InputDecoration(
                  hintText: AppTexts.noteSheetFieldHint,
                  hintStyle: text.small.copyWith(color: colors.textMuted),
                  hintMaxLines: 3,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ),
          SizedBox(height: space.sm),
          _ActionRow(
            key: const Key('task_note_attach'),
            icon: RbIcons.attachment,
            label: AppTexts.noteAttachRow,
            trailing: RbIcons.add,
            onTap: _openAttachments,
          ),
          for (final Attachment a in widget.savedAttachments)
            if (!_attachments.removedIds.contains(a.id))
              _FileRow(
                key: Key('task_note_file_${a.id}'),
                name: a.originalName,
                sizeBytes: a.sizeBytes,
                onRemove: () => _setFiles(
                  removedIds: <String>{..._attachments.removedIds, a.id},
                ),
              ),
          for (final (int i, StagedAttachment f) in _attachments.staged.indexed)
            _FileRow(
              key: Key('task_note_staged_$i'),
              name: f.name,
              sizeBytes: f.sizeBytes,
              onRemove: () => _setFiles(
                staged: <StagedAttachment>[..._attachments.staged]..removeAt(i),
              ),
            ),
          SizedBox(height: space.sm),
          _ActionRow(
            key: const Key('task_note_link_notes'),
            icon: RbIcons.noteLink,
            label: linked.isEmpty
                ? AppTexts.noteLinkRow
                : AppTexts.noteLinkedLabel,
            value: linked.isEmpty ? null : linked,
            trailing: RbIcons.chevronRight,
            highlighted: linked.isNotEmpty,
            onTap: _openLinks,
          ),
        ],
      ),
    );
  }
}

/// Baris aksi: ikon, judul (atau keterangan dan [value]), ikon di kanan.
class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    required this.trailing,
    required this.onTap,
    this.highlighted = false,
  });

  /// Kotak ikon lavender saat sudah tertaut.
  final bool highlighted;

  final IconData icon;
  final String label;
  final String? value;
  final IconData trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    final TextStyle strong = text.small.copyWith(
      color: colors.text,
      fontWeight: FontWeight.w600,
    );

    return Semantics(
      button: true,
      child: Material(
        color: colors.surfaceAlt,
        borderRadius: RbRadius.card,
        child: InkWell(
          borderRadius: RbRadius.card,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: space.md,
                vertical: space.sm,
              ),
              child: Row(
                children: <Widget>[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: highlighted ? colors.soft : colors.card,
                      borderRadius: RbRadius.input,
                    ),
                    child: SizedBox.square(
                      dimension: RbSize.chipHeight,
                      child: Icon(
                        icon,
                        size: RbSize.iconStatus,
                        color: colors.primary,
                      ),
                    ),
                  ),
                  SizedBox(width: space.md),
                  Expanded(
                    child: value == null
                        ? Text(label, style: strong)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(label, style: text.caption),
                              Text(
                                value!,
                                style: strong,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                  ),
                  Icon(trailing, size: RbSize.iconSmall, color: colors.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Satu berkas terlampir dengan tombol lepas.
class _FileRow extends StatelessWidget {
  const _FileRow({
    super.key,
    required this.name,
    required this.sizeBytes,
    required this.onRemove,
  });

  final String name;
  final int sizeBytes;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: space.xs),
      child: Row(
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.soft,
              borderRadius: RbRadius.input,
            ),
            child: SizedBox.square(
              dimension: RbSize.touchTarget,
              child: Icon(RbIcons.file, color: colors.primary),
            ),
          ),
          SizedBox(width: space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name,
                  style: text.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(AttachmentLabels.size(sizeBytes), style: text.caption),
              ],
            ),
          ),
          IconButton(
            tooltip: AppTexts.attachmentsRemove(name),
            constraints: const BoxConstraints(
              minWidth: RbSize.touchTarget,
              minHeight: RbSize.touchTarget,
            ),
            onPressed: onRemove,
            icon: Icon(RbIcons.close, color: colors.primary),
          ),
        ],
      ),
    );
  }
}
