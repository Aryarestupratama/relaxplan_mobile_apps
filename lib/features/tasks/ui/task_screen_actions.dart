import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_form_sheet.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Membuka formulir tugas (tambah bila [task] null, ubah bila ada) dan
/// menampilkan konfirmasi hangat setelahnya. Dipakai layar Tugas, Beranda,
/// dan Bagi dengan AI ([prefill]). Mengembalikan hasil formulir.
Future<TaskFormOutcome?> openTaskForm(
  BuildContext context, {
  Task? task,
  TaskDraft? prefill,
}) async {
  final TaskFormOutcome? outcome = await showTaskFormSheet(
    context,
    task: task,
    prefill: prefill,
  );
  if (outcome == null || !context.mounted) {
    return outcome;
  }
  Snack.show(context, switch (outcome) {
    TaskFormOutcome.created => AppTexts.taskAdded,
    TaskFormOutcome.updated => AppTexts.taskUpdated,
    TaskFormOutcome.deleted => AppTexts.taskDeleted,
  });
  return outcome;
}

/// Mengganti status selesai sebuah tugas. Menyelesaikan menampilkan Snack
/// dengan "Batalkan"; membuka lagi tugas yang selesai kembali ke Belum.
Future<void> toggleTaskDone(
  BuildContext context,
  WidgetRef ref,
  Task task,
) async {
  final TaskActions actions = ref.read(taskActionsProvider);

  if (task.status == TaskStatus.done) {
    final bool restored = await actions.setStatus(task.id, TaskStatus.todo);
    if (!restored && context.mounted) {
      Snack.show(context, AppTexts.errorGeneric);
    }
    return;
  }

  final int previous = task.status;
  final bool completed = await actions.setStatus(task.id, TaskStatus.done);
  if (!context.mounted) {
    return;
  }
  if (!completed) {
    Snack.show(context, AppTexts.errorGeneric);
    return;
  }
  Snack.show(
    context,
    AppTexts.taskDoneSnack,
    actionLabel: AppTexts.undo,
    onAction: () => unawaited(actions.setStatus(task.id, previous)),
  );
}
