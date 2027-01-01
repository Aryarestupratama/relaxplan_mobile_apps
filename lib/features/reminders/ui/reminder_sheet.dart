import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/shared/widgets/tap_shrink.dart';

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
            TapShrink(
              child: FilledButton(
                key: const Key('reminder_sheet_focus'),
                onPressed: () => pick(ReminderSheetAction.focus),
                child: const Text(AppTexts.focusOpen),
              ),
            ),
            SizedBox(height: space.sm),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (canComplete) ...<Widget>[
                    _Tile(
                      key: const Key('reminder_sheet_done'),
                      icon: RbIcons.check,
                      label: AppTexts.statusDone,
                      onTap: () => pick(ReminderSheetAction.done),
                    ),
                    SizedBox(width: space.sm),
                  ],
                  _Tile(
                    key: const Key('reminder_sheet_snooze'),
                    icon: RbIcons.clock,
                    label: AppTexts.inboxSnooze,
                    onTap: () => pick(ReminderSheetAction.snooze),
                  ),
                  SizedBox(width: space.sm),
                  _Tile(
                    key: const Key('reminder_sheet_open'),
                    icon: RbIcons.openUp,
                    label: AppTexts.focusOpenTask,
                    onTap: () => pick(ReminderSheetAction.openTask),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol aksi kecil: ikon di atas label.
class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    return Expanded(
      child: Semantics(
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
                padding: EdgeInsets.all(space.sm),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(icon, size: RbSize.iconSmall, color: colors.primary),
                    SizedBox(height: space.xs),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: context.rbText.small.copyWith(
                        color: colors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
