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
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/inbox/ui/notification_swipe.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/search/state/search_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';

/// Kartu catatan (mockup 32): topik, cuplikan isi, lalu kategori, tugas
/// tertaut, dan jumlah lampiran. Geser ke kiri (atau tekan lama) menampilkan
/// "Sematkan" dan "Hapus"; keduanya juga aksi TalkBack.
class NoteCard extends ConsumerWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.open,
    required this.onOpenChanged,
  });

  final Note note;

  /// Tombol aksi terbuka; dipegang daftar agar hanya satu yang terbuka.
  final bool open;
  final ValueChanged<bool> onOpenChanged;

  Future<void> _pin(WidgetRef ref) async {
    await ref
        .read(noteRepositoryProvider)
        .setPinned(note.id, pinned: !note.isPinned);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(noteRepositoryProvider);
    final bool yes = await AppConfirmDialog.show(
      context,
      title: AppTexts.noteDeleteTitle,
      message: AppTexts.noteDeleteBody,
      confirmLabel: AppTexts.delete,
    );
    if (yes) {
      await repository.delete(note.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Category? category = ref.watch(categoryMapProvider)[note.categoryId];
    final String? taskId = note.taskId;
    final Task? task = taskId == null
        ? null
        : ref.watch(taskByIdProvider(taskId)).value;
    final int minutes =
        (ref
                .watch(noteFocusSecondsProvider)
                .value?['$taskId|${note.noteDate}'] ??
            0) ~/
        Duration.secondsPerMinute;
    final String? body = note.body;
    final int files = ref.watch(
      searchAttachmentsProvider.select(
        (value) =>
            value.value
                ?.where((a) => a.ownerType == 'note' && a.ownerId == note.id)
                .length ??
            0,
      ),
    );
    final String pinLabel = note.isPinned
        ? AppTexts.noteUnpin
        : AppTexts.notePin;

    Widget meta(Widget leading, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        leading,
        SizedBox(width: space.xs),
        Flexible(
          child: Text(
            label,
            style: text.caption.copyWith(color: colors.textSecondary),
          ),
        ),
      ],
    );

    final Widget swipe = NotificationSwipe(
      revealed: open,
      onRevealedChanged: onOpenChanged,
      onSnooze: () => _pin(ref),
      onDelete: () => _delete(context, ref),
      snoozeSemantics: pinLabel,
      deleteSemantics: AppTexts.delete,
      flat: true,
      primaryBackground: colors.soft,
      deleteBackground: colors.danger,
      deleteColor: colors.onPrimary,
      primaryIcon: RbIcons.notePin,
      primaryLabel: pinLabel,
      primaryKey: Key('note_pin_${note.id}'),
      deleteKey: Key('note_delete_${note.id}'),
      hint: AppTexts.noteSwipeHint,
      child: GestureDetector(
        onLongPress: () => onOpenChanged(!open),
        child: Material(
          color: colors.card,
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: () async {
                if (open) {
                  onOpenChanged(false);
                  return;
                }
                await context.push(AppRoutes.notePath(note.id));
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(space.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      note.topic,
                      style: text.small.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (body != null && body.isNotEmpty) ...<Widget>[
                      SizedBox(height: space.xs),
                      Text(
                        body,
                        style: text.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    SizedBox(height: space.sm),
                    Wrap(
                      spacing: space.sm,
                      runSpacing: space.xs,
                      children: <Widget>[
                        if (category != null)
                          meta(
                            Container(
                              width: RbSize.categoryDot,
                              height: RbSize.categoryDot,
                              decoration: BoxDecoration(
                                color: colors.categoryDot(category.colorKey),
                                shape: BoxShape.circle,
                              ),
                            ),
                            category.name,
                          ),
                        if (task != null)
                          meta(
                            Icon(
                              RbIcons.noteLink,
                              size: RbSize.iconTiny,
                              color: colors.primary,
                            ),
                            task.title,
                          ),
                        if (files > 0)
                          meta(
                            Icon(
                              RbIcons.attachment,
                              size: RbSize.iconTiny,
                              color: colors.primary,
                            ),
                            '$files',
                          ),
                      ],
                    ),
                    if (task != null && minutes > 0) ...<Widget>[
                      SizedBox(height: space.xs),
                      Text(
                        AppTexts.noteFocusMinutes(minutes),
                        style: text.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(top: space.md),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: RbRadius.group,
          boxShadow: RbShadow.card(colors),
        ),
        // Tombol geser ikut terpotong di sudut kartu.
        child: ClipRRect(borderRadius: RbRadius.group, child: swipe),
      ),
    );
  }
}
