import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/attachments/ui/attachment_list_section.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/notes/ui/note_detail_task_card.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/app_motion.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/soft_panel.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

/// Detail catatan (SCR-P37, FR-P030, mockup 34): kategori, topik, tanggal
/// dan menit fokus, baris tugas terhubung, isi catatan, subtugas selesai,
/// lampiran, dan "Mulai fokus" bila ada tugas terhubung. Membaca data
/// lokal saja (RULE-P034). "Ubah" membuka formulir.
class NoteDetailScreen extends ConsumerWidget {
  const NoteDetailScreen({super.key, required this.noteId});

  final String noteId;

  Future<void> _delete(BuildContext context, WidgetRef ref, Note note) async {
    final repository = ref.read(noteRepositoryProvider);
    final bool yes = await AppConfirmDialog.show(
      context,
      title: AppTexts.noteDeleteTitle,
      message: AppTexts.noteDeleteBody,
      confirmLabel: AppTexts.delete,
    );
    if (!yes || !context.mounted) {
      return;
    }
    // Tutup dulu supaya layar tidak sempat menampilkan "tidak ditemukan".
    context.pop();
    await repository.delete(note.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Note?> async = ref.watch(noteByIdProvider(noteId));
    final Note? note = async.value;
    final String? taskId = note?.taskId;
    final Task? task = taskId == null
        ? null
        : ref.watch(taskByIdProvider(taskId)).value;
    final colors = context.rbColors;

    return Scaffold(
      backgroundColor: colors.surfaceAlt,
      appBar: AppBar(
        backgroundColor: colors.surfaceAlt,
        leading: IconButton(
          tooltip: AppTexts.back,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(RbIcons.back, color: colors.primary),
        ),
        actions: <Widget>[
          if (note != null) ...<Widget>[
            IconButton(
              key: const Key('note_detail_edit_button'),
              tooltip: AppTexts.noteEditTitle,
              onPressed: () =>
                  unawaited(context.push(AppRoutes.noteEditPath(note.id))),
              icon: Icon(RbIcons.edit, color: colors.primary),
            ),
            PopupMenuButton<String>(
              popUpAnimationStyle: appMenuMotion(context),
              shape: const RoundedRectangleBorder(borderRadius: RbRadius.card),
              key: const Key('note_detail_more_button'),
              tooltip: AppTexts.noteDetailMore,
              icon: Icon(RbIcons.more, color: colors.primary),
              onSelected: (String value) {
                if (value == 'pin') {
                  unawaited(
                    ref
                        .read(noteRepositoryProvider)
                        .setPinned(note.id, pinned: !note.isPinned),
                  );
                } else {
                  unawaited(_delete(context, ref, note));
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  key: const Key('note_detail_pin'),
                  value: 'pin',
                  child: Text(
                    note.isPinned ? AppTexts.noteUnpin : AppTexts.notePin,
                  ),
                ),
                const PopupMenuItem<String>(
                  key: Key('note_detail_delete'),
                  value: 'delete',
                  child: Text(AppTexts.delete),
                ),
              ],
            ),
          ],
        ],
      ),
      bottomNavigationBar: task == null ? null : _FocusBar(taskId: task.id),
      body: note != null
          ? _DetailBody(note: note, task: task)
          : async.isLoading
          ? const SizedBox.shrink()
          : Center(
              child: EmptyState(
                icon: RbIcons.navNotes,
                title: AppTexts.noteNotFoundTitle,
                message: AppTexts.noteNotFoundBody,
                actionLabel: AppTexts.back,
                onAction: () => Navigator.of(context).maybePop(),
              ),
            ),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.note, required this.task});

  final Note note;
  final Task? task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Category? category = ref.watch(categoryMapProvider)[note.categoryId];
    final Task? linked = task;
    final int minutes = linked == null
        ? 0
        : (ref
                      .watch(noteFocusSecondsProvider)
                      .value?['${linked.id}|${note.noteDate}'] ??
                  0) ~/
              Duration.secondsPerMinute;
    final String date = TaskLabels.longDate(note.noteDate);
    final String subtitle = minutes > 0
        ? '$date · ${AppTexts.noteFocusMinutes(minutes)}'
        : date;
    final String body = note.body?.trim() ?? '';
    final bool hasBody = body.isNotEmpty;
    final List<Subtask> doneSteps = linked == null
        ? const <Subtask>[]
        : (ref.watch(subtasksOfTaskProvider(linked.id)).value ??
                  const <Subtask>[])
              .where((Subtask s) => s.done)
              .toList();
    final Widget divider = Divider(
      height: RbSize.borderWidth,
      thickness: RbSize.borderWidth,
      color: colors.hairline,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.sm,
        space.screenPadding,
        space.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              ExcludeSemantics(
                child: Container(
                  width: RbSize.categoryDot,
                  height: RbSize.categoryDot,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: category == null
                        ? colors.textMuted
                        : colors.categoryDot(category.colorKey),
                  ),
                ),
              ),
              SizedBox(width: space.sm),
              Flexible(
                child: Text(
                  category?.name ?? AppTexts.noCategory,
                  style: text.caption,
                ),
              ),
            ],
          ),
          SizedBox(height: space.sm),
          Semantics(
            header: true,
            child: Text(
              note.topic,
              key: const Key('note_detail_topic'),
              style: text.h2,
            ),
          ),
          SizedBox(height: space.xs),
          Text(
            subtitle,
            key: const Key('note_detail_subtitle'),
            style: text.caption.copyWith(color: colors.textSecondary),
          ),
          if (linked != null) ...<Widget>[
            SizedBox(height: space.lg),
            SoftPanel(child: NoteDetailTaskCard(task: linked)),
          ],
          if (hasBody || doneSteps.isNotEmpty) ...<Widget>[
            SizedBox(height: space.lg),
            SoftPanel(
              padding: EdgeInsets.all(space.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (hasBody)
                    _NoteBody(key: const Key('note_detail_body'), body: body),
                  for (final (int i, Subtask step)
                      in doneSteps.indexed) ...<Widget>[
                    if (hasBody || i > 0) divider,
                    _DoneStep(title: step.title),
                  ],
                ],
              ),
            ),
          ],
          SizedBox(height: space.sectionGap),
          AttachmentsListSection(
            key: const Key('note_detail_attachments'),
            ownerType: AttachmentOwner.note,
            ownerId: note.id,
            boxed: true,
            detailStyle: true,
            typeIcons: true,
          ),
        ],
      ),
    );
  }
}

/// Isi catatan. Baris berawalan "- ", "* ", atau "• " tampil sebagai butir.
class _NoteBody extends StatelessWidget {
  const _NoteBody({super.key, required this.body});

  final String body;

  static final RegExp _bullet = RegExp(r'^\s*[-*•]\s+');

  @override
  Widget build(BuildContext context) {
    final TextStyle style = context.rbText.small.copyWith(
      color: context.rbColors.text,
    );
    final space = context.rbSpace;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final String line in body.split('\n'))
          if (_bullet.hasMatch(line))
            Padding(
              padding: EdgeInsets.only(bottom: space.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ExcludeSemantics(child: Text('•', style: style)),
                  SizedBox(width: space.sm),
                  Expanded(
                    child: Text(line.replaceFirst(_bullet, ''), style: style),
                  ),
                ],
              ),
            )
          else
            Text(line, style: style),
      ],
    );
  }
}

/// Subtugas selesai dari tugas terhubung; hanya tampilan.
class _DoneStep extends StatelessWidget {
  const _DoneStep({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    return Semantics(
      label: title,
      checked: true,
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: space.sm),
        child: Row(
          children: <Widget>[
            Container(
              width: RbSize.iconSmall,
              height: RbSize.iconSmall,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primary,
              ),
              child: Icon(
                RbIcons.check,
                size: RbSize.iconTiny,
                color: colors.card,
              ),
            ),
            SizedBox(width: space.md),
            Expanded(
              child: Text(
                title,
                style: context.rbText.small.copyWith(
                  color: colors.textSecondary,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bilah bawah: "Mulai fokus" untuk tugas yang terhubung. Tombol bagikan di
/// mockup tidak dibangun (RULE-P031).
class _FocusBar extends StatelessWidget {
  const _FocusBar({required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return Material(
      color: context.rbColors.surfaceAlt,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.all(space.screenPadding),
          child: SizedBox(
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: RbRadius.pill,
                boxShadow: RbShadow.panel(context.rbColors),
              ),
              child: TapShrink(
                child: FilledButton(
                  key: const Key('note_detail_focus_button'),
                  onPressed: () => unawaited(
                    context.push(AppRoutes.focusPath(taskId: taskId)),
                  ),
                  child: const Text(AppTexts.focusOpen),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
