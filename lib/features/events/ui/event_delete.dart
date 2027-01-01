import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/notifications/repeat_rule.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/events/state/event_reminder_providers.dart';
import 'package:relaxplan/features/events/ui/series_scope_dialog.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Meminta konfirmasi lalu menghapus acara; dipakai form dan daftar acara.
/// Untuk acara berulang pada kemunculan [occurrence] setelah yang pertama,
/// ditanyakan cakupannya. Mengembalikan true bila terhapus.
Future<bool> confirmAndDeleteEvent(
  BuildContext context,
  WidgetRef ref,
  EventReminder event, {
  required String occurrence,
}) async {
  final repository = ref.read(eventReminderRepositoryProvider);
  final bool midSeries =
      RepeatRule.parse(event.repeatRule) != null &&
      occurrence.compareTo(event.startsOn) > 0;
  SeriesScope scope = SeriesScope.all;
  if (midSeries) {
    final SeriesScope? picked = await showSeriesScopeDialog(
      context,
      title: AppTexts.seriesDeleteTitle,
      message: AppTexts.seriesDeleteBody,
      followingNote: AppTexts.seriesMessage(
        TaskLabels.formDate(occurrence, now: ref.read(clockProvider)()),
      ),
      destructive: true,
    );
    if (picked == null) {
      return false;
    }
    scope = picked;
  } else {
    final bool confirmed = await AppConfirmDialog.show(
      context,
      title: AppTexts.eventDeleteTitle,
      message: AppTexts.eventDeleteMessage(event.title),
      confirmLabel: AppTexts.delete,
      destructive: true,
    );
    if (!confirmed) {
      return false;
    }
  }
  if (!context.mounted) {
    return false;
  }
  try {
    if (scope == SeriesScope.following) {
      await repository.endBefore(event, occurrence);
    } else {
      await repository.delete(event.id);
    }
  } on Object {
    if (context.mounted) {
      Snack.show(context, AppTexts.eventSaveFailed);
    }
    return false;
  }
  return true;
}
