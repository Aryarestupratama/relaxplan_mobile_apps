import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/inbox/data/inbox_item.dart';
import 'package:relaxplan/features/inbox/data/snooze_option.dart';
import 'package:relaxplan/features/inbox/state/inbox_actions.dart';
import 'package:relaxplan/features/inbox/state/inbox_providers.dart';
import 'package:relaxplan/features/inbox/ui/inbox_labels.dart';
import 'package:relaxplan/features/reminders/ui/reminder_sheet.dart';
import 'package:relaxplan/features/reminders/ui/reminder_sheet_labels.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Menampilkan sheet Pengingat (mockup 28) dan menjalankan pilihannya dengan
/// aksi yang sudah ada: Fokus untuk tugas, ganti status selesai, Tunda
/// 10 menit lewat Kotak Notifikasi (FR-P027), dan Detail tugas.
abstract final class ReminderSheetFlow {
  static Future<void> run(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
    final String when = ReminderSheetLabels.when(
      task: task,
      clock: ref.read(dayClockProvider),
      now: ref.read(clockProvider)(),
    );
    final ReminderSheetAction? action = await ReminderSheet.show(
      context,
      task: task,
      when: when,
    );
    if (action == null || !context.mounted) {
      return;
    }
    switch (action) {
      case ReminderSheetAction.focus:
        unawaited(context.push<void>(AppRoutes.focusPath(taskId: task.id)));
      case ReminderSheetAction.openTask:
        unawaited(context.push<void>(AppRoutes.taskDetailPath(task.id)));
      case ReminderSheetAction.done:
        await complete(context, ref, task);
      case ReminderSheetAction.snooze:
        await snooze(context, ref, task.id);
    }
  }

  /// Menandai selesai. Tugas yang sudah selesai dibiarkan (tombol notifikasi
  /// lama tidak boleh membukanya kembali).
  static Future<void> complete(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
    if (task.status != TaskStatus.done) {
      await toggleTaskDone(context, ref, task);
    }
  }

  /// Menunda pengingat terakhir yang sudah berbunyi untuk [taskId]. Payload
  /// notifikasi hanya berisi ID tugas (RULE-P045), jadi barisnya dicari di
  /// Kotak Notifikasi.
  static Future<void> snooze(
    BuildContext context,
    WidgetRef ref,
    String taskId,
  ) async {
    final DateTime now = ref.read(clockProvider)();
    DateTime? until;
    try {
      final List<InboxItem> rows = await ref.read(inboxRowsProvider.future);
      InboxItem? latest;
      for (final InboxItem item in rows) {
        if (item.taskId != taskId || item.firedAt.isAfter(now)) {
          continue;
        }
        if (latest == null || item.firedAt.isAfter(latest.firedAt)) {
          latest = item;
        }
      }
      if (latest != null) {
        until = await ref
            .read(inboxActionsProvider)
            .snooze(latest, SnoozeOption.shortWhile);
      }
    } on Object {
      until = null;
    }
    if (!context.mounted) {
      return;
    }
    Snack.show(
      context,
      until == null
          ? AppTexts.inboxSnoozeFailed
          : InboxLabels.snoozedDone(until, now),
    );
  }
}
