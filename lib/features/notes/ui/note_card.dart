import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/inbox/ui/notification_swipe.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu catatan (mockup 32): topik, cuplikan isi, lalu kategori dan tugas
/// tertaut. Geser ke kiri (atau tekan lama) menampilkan "Sematkan" dan
/// "Hapus"; keduanya juga aksi TalkBack.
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
    final String pinLabel = note.isPinned
        ? AppTexts.noteUnpin
        : AppTexts.notePin;

    Widget meta(Widget leading, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        leading,
        SizedBox(width: space.xs),
        Flexible(child: Text(label, style: text.small)),
      ],
    );

    return NotificationSwipe(
      revealed: open,
      onRevealedChanged: onOpenChanged,
      onSnooze: () => _pin(ref),
      onDelete: () => _delete(context, ref),
      snoozeSemantics: pinLabel,
      deleteSemantics: AppTexts.delete,
      primaryIcon: RbIcons.notePin,
      primaryLabel: pinLabel,
      primaryKey: Key('note_pin_${note.id}'),
      deleteKey: Key('note_delete_${note.id}'),
      hint: AppTexts.noteSwipeHint,
      child: GestureDetector(
        onLongPress: () => onOpenChanged(!open),
        child: SurfaceCard(
          onTap: () async {
            if (open) {
              onOpenChanged(false);
              return;
            }
            await context.push(AppRoutes.notePath(note.id));
          },
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  note.topic,
                  style: text.h3,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (body != null && body.isNotEmpty)
                  Text(
                    body,
                    style: text.small.copyWith(color: colors.textSecondary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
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
                  ],
                ),
                if (task != null && minutes > 0)
                  Text(
                    AppTexts.noteFocusMinutes(minutes),
                    style: text.caption.copyWith(color: colors.textSecondary),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
