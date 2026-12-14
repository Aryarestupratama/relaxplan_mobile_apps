import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/notes/state/note_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu catatan (mockup 21). Geser ke kiri (atau tekan lama) menampilkan
/// "Sematkan" dan "Hapus".
class NoteCard extends ConsumerStatefulWidget {
  const NoteCard({super.key, required this.note});

  final Note note;

  @override
  ConsumerState<NoteCard> createState() => _NoteCardState();
}

class _NoteCardState extends ConsumerState<NoteCard> {
  bool _open = false;

  void _show(bool open) => setState(() => _open = open);

  Future<void> _pin() async {
    _show(false);
    await ref
        .read(noteRepositoryProvider)
        .setPinned(widget.note.id, pinned: !widget.note.isPinned);
  }

  Future<void> _delete() async {
    final repository = ref.read(noteRepositoryProvider);
    final bool yes = await AppConfirmDialog.show(
      context,
      title: AppTexts.noteDeleteTitle,
      message: AppTexts.noteDeleteBody,
      confirmLabel: AppTexts.delete,
    );
    if (yes) {
      await repository.delete(widget.note.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Note note = widget.note;
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final category = ref.watch(categoryMapProvider)[note.categoryId];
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

    final Widget card = SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(note.topic, style: text.h3),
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
                AppChip(
                  label: category.name,
                  icon: RbIcons.category(category.iconKey),
                  background: colors.categoryBackground(category.colorKey),
                  dense: true,
                ),
              if (task != null)
                AppChip(label: task.title, icon: RbIcons.noteLink, dense: true),
            ],
          ),
          if (task != null && minutes > 0)
            Text(
              AppTexts.noteFocusMinutes(minutes),
              style: text.caption.copyWith(color: colors.textSecondary),
            ),
        ],
      ),
    );

    return Semantics(
      container: true,
      customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
        CustomSemanticsAction(label: pinLabel): _pin,
        const CustomSemanticsAction(label: AppTexts.delete): _delete,
      },
      child: GestureDetector(
        onTap: () async {
          await context.push(AppRoutes.notePath(note.id));
        },
        onLongPress: () => _show(!_open),
        onHorizontalDragEnd: (details) =>
            _show((details.primaryVelocity ?? 0) < 0),
        child: Row(
          children: <Widget>[
            Expanded(child: card),
            if (_open)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  TextButton.icon(
                    key: Key('note_pin_${note.id}'),
                    onPressed: _pin,
                    icon: const Icon(RbIcons.notePin),
                    label: Text(pinLabel),
                  ),
                  TextButton.icon(
                    key: Key('note_delete_${note.id}'),
                    onPressed: _delete,
                    icon: const Icon(RbIcons.delete),
                    label: const Text(AppTexts.delete),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
