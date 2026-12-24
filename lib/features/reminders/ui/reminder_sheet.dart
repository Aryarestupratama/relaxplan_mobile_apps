import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Pilihan di sheet Pengingat.
enum ReminderSheetAction { focus, done, snooze, openTask }

/// Sheet Pengingat di atas Beranda saat notifikasi tugas diketuk (mockup 28):
/// judul tugas, waktu, "Mulai fokus", lalu Selesai, Tunda, Buka tugas.
/// Hasilnya [ReminderSheetAction] yang dipilih, atau null bila ditutup.
/// "Selesai" tidak ditampilkan bila tugas sudah selesai.
abstract final class ReminderSheet {
  static Future<ReminderSheetAction?> show(
    BuildContext context, {
    required Task task,
    required String when,
  }) {
    return showModalBottomSheet<ReminderSheetAction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      barrierColor: context.rbColors.primary.withValues(alpha: 0.4),
      // Pengurangan gerak: sheet langsung tampil (RULE-P055).
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (BuildContext sheetContext) => _ReminderSheetBody(
        title: task.title,
        when: when,
        canComplete: task.status != TaskStatus.done,
      ),
    );
  }
}

class _ReminderSheetBody extends StatelessWidget {
  const _ReminderSheetBody({
    required this.title,
    required this.when,
    required this.canComplete,
  });

  final String title;
  final String when;
  final bool canComplete;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    void pick(ReminderSheetAction action) => Navigator.of(context).pop(action);

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          space.screenPadding,
          0,
          space.screenPadding,
          space.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(header: true, child: Text(title, style: text.h3)),
            if (when.isNotEmpty) ...<Widget>[
              SizedBox(height: space.xs),
              Row(
                children: <Widget>[
                  Icon(
                    RbIcons.clock,
                    size: RbSize.iconTiny,
                    color: colors.textSecondary,
                  ),
                  SizedBox(width: space.xs),
                  Expanded(
                    child: Text(
                      when,
                      style: text.small.copyWith(color: colors.textSecondary),
                    ),
                  ),
                ],
              ),
            ],
            SizedBox(height: space.lg),
            FilledButton(
              key: const Key('reminder_sheet_focus'),
              onPressed: () => pick(ReminderSheetAction.focus),
              child: const Text(AppTexts.focusOpen),
            ),
            SizedBox(height: space.xs),
            Row(
              children: <Widget>[
                if (canComplete)
                  Expanded(
                    child: TextButton(
                      key: const Key('reminder_sheet_done'),
                      onPressed: () => pick(ReminderSheetAction.done),
                      child: const Text(
                        AppTexts.statusDone,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                Expanded(
                  child: TextButton(
                    key: const Key('reminder_sheet_snooze'),
                    onPressed: () => pick(ReminderSheetAction.snooze),
                    child: const Text(
                      AppTexts.inboxSnooze,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    key: const Key('reminder_sheet_open'),
                    onPressed: () => pick(ReminderSheetAction.openTask),
                    child: const Text(
                      AppTexts.focusOpenTask,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
