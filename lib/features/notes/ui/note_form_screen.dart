import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/attachments/data/attachment_staging.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/attachments/state/attachment_form_actions.dart';
import 'package:relaxplan/features/attachments/state/attachment_view_providers.dart';
import 'package:relaxplan/features/attachments/ui/attachment_list_section.dart';
import 'package:relaxplan/features/attachments/ui/task_attachments_sheet.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/focus/ui/focus_task_picker.dart';
import 'package:relaxplan/features/notes/data/note_draft.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/notes/ui/note_attach_box.dart';
import 'package:relaxplan/features/notes/ui/note_understanding_picker.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_bottom_sheet.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/date_time_pill.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/input_field.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Catatan baru atau ubah catatan (FR-P030, mockup 22 dan 33). Membaca dan menulis
/// data lokal saja, jadi bekerja tanpa internet (RULE-P034).
class NoteFormScreen extends ConsumerWidget {
  const NoteFormScreen({super.key, this.noteId, this.initialTaskId});

  /// Null berarti catatan baru.
  final String? noteId;

  /// Tugas yang sudah terpilih untuk catatan baru (dari Detail tugas).
  final String? initialTaskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? id = noteId;
    if (id == null) {
      return _NoteFormBody(initialTaskId: initialTaskId);
    }
    final AsyncValue<Note?> note = ref.watch(noteByIdProvider(id));
    final Note? loaded = note.value;
    if (loaded != null) {
      return _NoteFormBody(key: ValueKey<String>(loaded.id), note: loaded);
    }
    return Scaffold(
      appBar: AppBar(title: const Text(AppTexts.noteEditTitle)),
      body: note.isLoading
          ? const Center(child: CircularProgressIndicator())
          : const EmptyState(
              icon: RbIcons.navNotes,
              title: AppTexts.noteNotFoundTitle,
              message: AppTexts.noteNotFoundBody,
            ),
    );
  }
}

class _NoteFormBody extends ConsumerStatefulWidget {
  const _NoteFormBody({super.key, this.note, this.initialTaskId});

  final Note? note;
  final String? initialTaskId;

  @override
  ConsumerState<_NoteFormBody> createState() => _NoteFormBodyState();
}

class _NoteFormBodyState extends ConsumerState<_NoteFormBody> {
  late final TextEditingController _topic;
  late final TextEditingController _body;
  late String _date;
  String? _categoryId;
  String? _taskId;
  int? _understanding;
  NoteFormErrors _errors = const NoteFormErrors();
  bool _saving = false;
  bool _failed = false;

  /// Perubahan lampiran yang menunggu tombol simpan (mockup P101c).
  AttachmentSelection _attachments = const AttachmentSelection();

  @override
  void initState() {
    super.initState();
    final Note? note = widget.note;
    _topic = TextEditingController(text: note?.topic ?? '');
    _body = TextEditingController(text: note?.body ?? '');
    _date = note?.noteDate ?? ref.read(noteTodayProvider);
    _categoryId = note?.categoryId;
    _taskId = note?.taskId ?? widget.initialTaskId;
    _understanding = note?.understanding;
  }

  @override
  void dispose() {
    _topic.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = ref.read(clockProvider)();
    final DateTime initial = FloatingTime.parseDate(_date) ?? now;
    final DateTime first = DateTime(AppConstants.datePickerFirstYear);
    final DateTime last = DateTime(AppConstants.datePickerLastYear, 12, 31);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: initial.isBefore(first) ? initial : first,
      lastDate: initial.isAfter(last) ? initial : last,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _date = FloatingTime.formatDate(picked));
  }

  Future<void> _pickCategory(List<Category> categories) async {
    // Teks kosong berarti "tanpa kategori"; null berarti sheet ditutup.
    final String? picked = await AppBottomSheet.show<String>(
      context,
      title: AppTexts.noteCategoryTitle,
      builder: (sheetContext) =>
          _CategorySheet(categories: categories, selectedId: _categoryId),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _categoryId = picked.isEmpty ? null : picked);
  }

  Future<void> _pickTask() async {
    final String? picked = await FocusTaskPicker.show(context);
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _taskId = picked);
  }

  List<Attachment> _savedAttachments() {
    final Note? note = widget.note;
    if (note == null) {
      return const <Attachment>[];
    }
    return ref
            .read(
              attachmentsOfOwnerProvider((
                type: AttachmentOwner.note,
                id: note.id,
              )),
            )
            .value ??
        const <Attachment>[];
  }

  int get _attachmentCount =>
      _savedAttachments()
          .where((Attachment a) => !_attachments.removedIds.contains(a.id))
          .length +
      _attachments.staged.length;

  Future<void> _openAttachments() async {
    final AttachmentSelection? result = await showTaskAttachmentsSheet(
      context,
      existing: _savedAttachments(),
      selection: _attachments,
      ownerType: AttachmentOwner.note,
      ownerId: widget.note?.id,
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() => _attachments = result);
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    final NoteFormErrors errors = NoteValidator.validate(
      topic: _topic.text,
      body: _body.text,
      topicRequired: AppTexts.noteTopicRequired,
      topicTooLong: AppTexts.noteTopicTooLong,
      bodyTooLong: AppTexts.noteBodyTooLong,
    );
    setState(() {
      _errors = errors;
      _failed = false;
    });
    if (!errors.isEmpty) {
      return;
    }
    setState(() => _saving = true);
    final NoteDraft draft = NoteDraft(
      noteDate: _date,
      topic: _topic.text,
      body: _body.text,
      taskId: _taskId,
      categoryId: _categoryId,
      understanding: _understanding,
    );
    final repository = ref.read(noteRepositoryProvider);
    final Note? existing = widget.note;
    String? savedId = existing?.id;
    try {
      if (existing == null) {
        savedId = await repository.create(draft);
      } else {
        await repository.update(existing.id, draft);
      }
    } on Object {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
      return;
    }
    bool attachmentsOk = true;
    if (savedId != null && !_attachments.isEmpty) {
      attachmentsOk = await AttachmentFormActions.apply(
        ref,
        ownerType: AttachmentOwner.note,
        ownerId: savedId,
        selection: _attachments,
      );
    }
    if (!mounted) {
      return;
    }
    Snack.show(
      context,
      attachmentsOk ? AppTexts.noteSaved : AppTexts.attachmentsSomeNotSavedNote,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    final TextStyle label = context.rbText.small.copyWith(
      color: context.rbColors.primary,
    );
    final bool isEdit = widget.note != null;
    final List<Category> categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final Category? category = categories
        .where((c) => c.id == _categoryId)
        .firstOrNull;
    final String? taskId = _taskId;
    final Task? task = taskId == null
        ? null
        : ref.watch(taskByIdProvider(taskId)).value;
    final DateTime now = ref.watch(clockProvider)();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: AppTexts.close,
          icon: const Icon(RbIcons.close),
          onPressed: () => context.pop(),
        ),
        title: Semantics(
          header: true,
          child: Text(isEdit ? AppTexts.noteEditTitle : AppTexts.noteNewTitle),
        ),
        actions: <Widget>[
          TextButton(
            key: const Key('note_save_header'),
            onPressed: _saving ? null : _save,
            child: const Text(AppTexts.noteSaveShort),
          ),
          SizedBox(width: space.sm),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(space.screenPadding),
                children: <Widget>[
                  if (_failed) ...<Widget>[
                    ErrorAlert(
                      icon: RbIcons.errorField,
                      message: AppTexts.errorGeneric,
                      onRetry: _save,
                    ),
                    SizedBox(height: space.lg),
                  ],
                  Row(
                    spacing: space.sm,
                    children: <Widget>[
                      Expanded(
                        child: DateTimePill(
                          key: const Key('note_date_pill'),
                          icon: RbIcons.calendar,
                          hint: AppTexts.noteDateSemantics,
                          value: TaskLabels.shortFormDate(_date, now: now),
                          semanticsLabel: AppTexts.noteDateSemantics,
                          onTap: _pickDate,
                          stretch: true,
                          showChevron: false,
                        ),
                      ),
                      Expanded(
                        child: DateTimePill(
                          key: const Key('note_category_pill'),
                          icon: category == null
                              ? RbIcons.uncategorized
                              : RbIcons.category(category.iconKey),
                          hint: AppTexts.noteCategoryHint,
                          value: category?.name,
                          semanticsLabel: AppTexts.noteCategorySemantics,
                          onTap: () => _pickCategory(categories),
                          stretch: true,
                          showChevron: false,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: space.lg),
                  InputField(
                    key: const Key('note_topic_field'),
                    label: AppTexts.noteTopicLabel,
                    hint: AppTexts.noteTopicHint,
                    controller: _topic,
                    errorText: _errors.topic,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) {
                      if (_errors.topic != null) {
                        setState(
                          () => _errors = NoteFormErrors(body: _errors.body),
                        );
                      }
                    },
                  ),
                  SizedBox(height: space.lg),
                  Text(AppTexts.noteLinkLabel, style: label),
                  SizedBox(height: space.xs),
                  _TaskLinkRow(
                    title: task?.title,
                    onTap: _pickTask,
                    onClear: taskId == null
                        ? null
                        : () => setState(() => _taskId = null),
                  ),
                  SizedBox(height: space.lg),
                  InputField(
                    key: const Key('note_body_field'),
                    label: AppTexts.noteBodyLabel,
                    hint: AppTexts.noteBodyHint,
                    controller: _body,
                    errorText: _errors.body,
                    maxLines: 8,
                    keyboardType: TextInputType.multiline,
                  ),
                  SizedBox(height: space.lg),
                  Text(AppTexts.noteUnderstandingLabel, style: label),
                  SizedBox(height: space.sm),
                  NoteUnderstandingPicker(
                    value: _understanding,
                    onChanged: (value) =>
                        setState(() => _understanding = value),
                  ),
                  SizedBox(height: space.lg),
                  if (widget.note != null)
                    AttachmentsListSection(
                      key: const Key('note_attachments_list'),
                      ownerType: AttachmentOwner.note,
                      ownerId: widget.note!.id,
                      showTitle: false,
                    ),
                  NoteAttachBox(
                    key: const Key('note_attachments_button'),
                    onTap: _openAttachments,
                    label: _attachmentCount == 0
                        ? AppTexts.noteAttachmentsAdd
                        : AppTexts.noteAttachmentsCount(_attachmentCount),
                  ),
                  SizedBox(height: space.lg),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(space.screenPadding),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('note_save_button'),
                  onPressed: _saving ? null : _save,
                  child: const Text(AppTexts.noteSaveButton),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Baris "Hubungkan ke tugas" (mockup 33): ikon tautan, "Tugas terkait",
/// judul tugas di kanan dan panah; tombol lepas muncul bila sudah terhubung.
class _TaskLinkRow extends StatelessWidget {
  const _TaskLinkRow({required this.title, required this.onTap, this.onClear});

  final String? title;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? shown = title;
    return Row(
      children: <Widget>[
        Expanded(
          child: Semantics(
            button: true,
            label: shown == null
                ? AppTexts.noteLinkLabel
                : '${AppTexts.noteLinkLabel}, $shown',
            excludeSemantics: true,
            onTap: onTap,
            child: InkWell(
              key: const Key('note_task_pill'),
              onTap: onTap,
              borderRadius: RbRadius.input,
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: RbSize.touchTarget,
                ),
                padding: EdgeInsets.symmetric(horizontal: space.lg),
                decoration: BoxDecoration(
                  borderRadius: RbRadius.input,
                  border: Border.all(
                    color: colors.border,
                    width: RbSize.borderWidth,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      RbIcons.noteLink,
                      size: RbSize.iconSmall,
                      color: colors.primary,
                    ),
                    SizedBox(width: space.sm),
                    Text(
                      AppTexts.noteLinkRelated,
                      style: text.body.copyWith(color: colors.primary),
                    ),
                    SizedBox(width: space.sm),
                    Expanded(
                      child: Text(
                        shown ?? AppTexts.noteLinkHint,
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.small.copyWith(
                          color: shown == null
                              ? colors.textMuted
                              : colors.textSecondary,
                        ),
                      ),
                    ),
                    SizedBox(width: space.xs),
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
        ),
        if (onClear != null)
          IconButton(
            key: const Key('note_task_clear'),
            tooltip: AppTexts.noteLinkRemove,
            icon: Icon(RbIcons.close, color: colors.textSecondary),
            onPressed: onClear,
          ),
        SizedBox(width: space.xs),
      ],
    );
  }
}

/// Isi sheet pilih kategori; mengembalikan ID, atau teks kosong untuk tanpa
/// kategori.
class _CategorySheet extends StatelessWidget {
  const _CategorySheet({required this.categories, required this.selectedId});

  final List<Category> categories;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        0,
        space.screenPadding,
        space.screenPadding,
      ),
      child: Wrap(
        spacing: space.sm,
        runSpacing: space.sm,
        children: <Widget>[
          for (final Category c in categories)
            AppChip(
              label: c.name,
              icon: RbIcons.category(c.iconKey),
              background: colors.categoryBackground(c.colorKey),
              selected: selectedId == c.id,
              onTap: () => Navigator.of(context).pop(c.id),
            ),
          AppChip(
            label: AppTexts.noCategory,
            icon: RbIcons.uncategorized,
            selected: selectedId == null,
            onTap: () => Navigator.of(context).pop(''),
          ),
        ],
      ),
    );
  }
}
