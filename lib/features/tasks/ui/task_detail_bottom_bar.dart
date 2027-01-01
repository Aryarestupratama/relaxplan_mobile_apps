import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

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
          child: Builder(
            builder: (BuildContext context) {
              final Widget done = Semantics(
                button: true,
                label: label,
                excludeSemantics: true,
                onTap: onToggleDone,
                child: TapShrink(
                  child: OutlinedButton.icon(
                    key: const Key('task_detail_done_button'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(
                        RbSize.touchTarget,
                        RbSize.touchTarget,
                      ),
                      backgroundColor: isDone ? colors.primary : null,
                      foregroundColor: isDone
                          ? colors.onPrimary
                          : colors.primary,
                    ),
                    onPressed: onToggleDone,
                    icon: const Icon(RbIcons.check, size: RbSize.iconSmall),
                    label: const Text(AppTexts.statusDone),
                  ),
                ),
              );
              final Widget? focus = isDone
                  ? null
                  : TapShrink(
                      child: FilledButton.icon(
                        key: const Key('task_detail_focus_button'),
                        onPressed: onFocus,
                        icon: const Icon(RbIcons.focus),
                        label: const Text(AppTexts.focusOpen),
                      ),
                    );
              // Teks besar: tombol ditumpuk agar keduanya tetap lebar.
              if (MediaQuery.textScalerOf(context).scale(16) >= 24) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (focus != null) ...<Widget>[
                      focus,
                      SizedBox(height: space.sm),
                    ],
                    done,
                  ],
                );
              }
              return Row(
                children: <Widget>[
                  if (focus != null) ...<Widget>[
                    Expanded(child: focus),
                    SizedBox(width: space.sm),
                  ] else
                    const Spacer(),
                  IntrinsicWidth(child: done),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
