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
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/attachments/data/attachment_values.dart';
import 'package:relaxplan/features/attachments/ui/attachment_list_section.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/notes/ui/note_detail_task_card.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';

/// Detail catatan (SCR-P37, FR-P030, mockup 34): kategori, topik, tanggal
/// dan menit fokus, kartu tugas terhubung, isi catatan, lampiran, kalimat
/// penyemangat, dan "Mulai fokus" bila ada tugas terhubung. Membaca data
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
      appBar: AppBar(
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
    final String? body = note.body?.trim();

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
                  style: text.small,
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
            style: text.small.copyWith(color: colors.textSecondary),
          ),
          if (linked != null) ...<Widget>[
            SizedBox(height: space.lg),
            NoteDetailTaskCard(task: linked),
          ],
          if (body != null && body.isNotEmpty) ...<Widget>[
            SizedBox(height: space.lg),
            Text(body, key: const Key('note_detail_body'), style: text.body),
          ],
          SizedBox(height: space.sectionGap),
          AttachmentsListSection(
            key: const Key('note_detail_attachments'),
            ownerType: AttachmentOwner.note,
            ownerId: note.id,
            trailingGap: space.sectionGap,
          ),
          Container(
            key: const Key('note_detail_encourage'),
            padding: EdgeInsets.all(space.lg),
            decoration: BoxDecoration(
              color: colors.softLavender.withValues(alpha: 0.4),
              borderRadius: RbRadius.card,
            ),
            child: Text(AppTexts.noteDetailEncourage, style: text.small),
          ),
        ],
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
      color: context.rbColors.card,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            space.screenPadding,
            space.sm,
            space.screenPadding,
            space.sm,
          ),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('note_detail_focus_button'),
              onPressed: () => unawaited(
                context.push(AppRoutes.focusPath(taskId: taskId)),
              ),
              icon: const Icon(RbIcons.focus),
              label: const Text(AppTexts.focusOpen),
            ),
          ),
        ),
      ),
    );
  }
}
