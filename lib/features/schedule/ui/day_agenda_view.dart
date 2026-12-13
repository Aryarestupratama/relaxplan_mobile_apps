import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/schedule/state/day_agenda.dart';
import 'package:relaxplan/features/schedule/ui/timeline_block_row.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_card.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';

/// Isi satu hari pada Jadwal minggu (SCR-P24): timeline blok waktu, lalu
/// tugas pada tanggal itu yang tidak punya jam mulai. Hari tanpa tugas
/// menampilkan keadaan kosong dengan aksi tambah (tanggal sudah terisi).
class DayAgendaView extends ConsumerWidget {
  const DayAgendaView({super.key, required this.agenda, this.embedded = false});

  final DayAgenda agenda;

  /// True bila dipasang di dalam daftar gulir milik layar (Jadwal bulan):
  /// isi tidak menggulir sendiri dan mengikuti tinggi isinya.
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.rbText;
    final space = context.rbSpace;

    if (agenda.isEmpty) {
      final Widget empty = EmptyState(
        icon: RbIcons.tasksEmpty,
        title: AppTexts.scheduleEmptyTitle,
        message: AppTexts.scheduleEmptyMessage,
        actionLabel: AppTexts.addTask,
        onAction: () => unawaited(
          openTaskForm(
            context,
            prefill: TaskDraft(title: '', dueDate: agenda.date),
          ),
        ),
      );
      if (embedded) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: space.lg),
          child: empty,
        );
      }
      return Center(child: SingleChildScrollView(child: empty));
    }

    final Map<String, Category> categories = ref.watch(categoryMapProvider);
    final DayClock clock = ref.watch(dayClockProvider);
    final DateTime now = ref.watch(clockProvider)();
    final Map<String, SubtaskProgress> progress = ref.watch(
      subtaskProgressProvider,
    );

    Category? categoryOf(Task task) {
      final String? id = task.categoryId;
      return id == null ? null : categories[id];
    }

    Widget header(String title) => Padding(
      padding: EdgeInsets.only(bottom: space.sm),
      child: Semantics(header: true, child: Text(title, style: text.h3)),
    );

    final EdgeInsets padding = EdgeInsets.fromLTRB(
      space.screenPadding,
      space.sm,
      space.screenPadding,
      space.xl,
    );
    final List<Widget> children = <Widget>[
      if (agenda.blocks.isNotEmpty) ...<Widget>[
        header(AppTexts.scheduleTimelineTitle),
        for (final TimeBlock block in agenda.blocks)
          Padding(
            padding: EdgeInsets.only(bottom: space.cardGap),
            child: TimelineBlockRow(
              block: block,
              category: categoryOf(block.task),
              onOpen: () => unawaited(
                context.push(AppRoutes.taskDetailPath(block.task.id)),
              ),
              onToggleDone: () =>
                  unawaited(toggleTaskDone(context, ref, block.task)),
              conflict: agenda.isConflict(block.task),
              pastBedtime: agenda.isPastBedtime(block.task),
              onReschedule: () =>
                  unawaited(openTaskForm(context, task: block.task)),
            ),
          ),
        SizedBox(height: space.sm),
      ],
      if (agenda.untimed.isNotEmpty) ...<Widget>[
        header(AppTexts.scheduleAllDayTitle),
        for (final Task task in agenda.untimed)
          Padding(
            padding: EdgeInsets.only(bottom: space.cardGap),
            child: TaskCard(
              task: task,
              category: categoryOf(task),
              clock: clock,
              now: now,
              subtaskProgress: progress[task.id],
              onToggleDone: () => unawaited(toggleTaskDone(context, ref, task)),
              onOpen: () =>
                  unawaited(context.push(AppRoutes.taskDetailPath(task.id))),
              onReschedule: () => unawaited(openTaskForm(context, task: task)),
            ),
          ),
      ],
    ];

    if (embedded) {
      return Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );
    }
    return ListView(padding: padding, children: children);
  }
}
