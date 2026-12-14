import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Bilah bawah Detail tugas (mockup 15): "Mulai fokus" dan tombol bulat
/// centang yang menyelesaikan tugas (atau membatalkan selesai). "Mulai
/// fokus" disembunyikan bila tugas sudah selesai.
class TaskDetailBottomBar extends StatelessWidget {
  const TaskDetailBottomBar({
    super.key,
    required this.title,
    required this.isDone,
    required this.onFocus,
    required this.onToggleDone,
  });

  final String title;
  final bool isDone;
  final VoidCallback onFocus;
  final VoidCallback onToggleDone;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final String label = isDone
        ? AppTexts.markNotDone(title)
        : AppTexts.markDone(title);

    return Material(
      color: colors.card,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            space.screenPadding,
            space.sm,
            space.screenPadding,
            space.sm,
          ),
          child: Row(
            children: <Widget>[
              if (!isDone)
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('task_detail_focus_button'),
                    onPressed: onFocus,
                    icon: const Icon(RbIcons.focus),
                    label: const Text(AppTexts.focusOpen),
                  ),
                )
              else
                const Spacer(),
              SizedBox(width: space.sm),
              Semantics(
                button: true,
                label: label,
                excludeSemantics: true,
                onTap: onToggleDone,
                child: IconButton.outlined(
                  key: const Key('task_detail_done_button'),
                  tooltip: label,
                  constraints: const BoxConstraints(
                    minWidth: RbSize.touchTarget,
                    minHeight: RbSize.touchTarget,
                  ),
                  style: isDone
                      ? IconButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                        )
                      : null,
                  onPressed: onToggleDone,
                  icon: const Icon(RbIcons.check),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
