import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/core/time/sleep_window.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/schedule/state/day_agenda.dart';
import 'package:relaxplan/features/schedule/ui/conflict_banner.dart';
import 'package:relaxplan/features/schedule/ui/sleep_time_row.dart';
import 'package:relaxplan/features/schedule/ui/timeline_block_card.dart';
import 'package:relaxplan/features/schedule/ui/timeline_row.dart';
import 'package:relaxplan/features/schedule/ui/today_button.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/sleep/state/sleep_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_card.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';

/// Isi satu hari pada Jadwal (SCR-P24, SCR-P25; mockup 13): ringkasan
/// bentrok, timeline blok waktu dengan penanda "Waktu tidur", lalu tugas
/// pada tanggal itu yang tidak punya jam mulai. Dua blok bentrok tampil
/// berdampingan bila layar dan ukuran teks memungkinkan. Hari tanpa tugas
/// menampilkan keadaan kosong dengan aksi tambah (tanggal sudah terisi).
class DayAgendaView extends ConsumerWidget {
  const DayAgendaView({
    super.key,
    required this.agenda,
    this.embedded = false,
    this.isToday = false,
    this.onToday,
  });

  /// Skala teks di atas ini menumpuk blok bentrok, bukan berdampingan.
  static const double _stackedTextScale = 1.3;

  final DayAgenda agenda;

  /// True bila dipasang di dalam daftar gulir milik layar (Jadwal bulan):
  /// isi tidak menggulir sendiri dan mengikuti tinggi isinya.
  final bool embedded;

  /// Hari yang ditampilkan adalah hari ini (kalimat ringkasan bentrok).
  final bool isToday;

  /// Bila diberikan, tampil tombol "Hari ini" (Jadwal minggu).
  final VoidCallback? onToday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.rbText;
    final space = context.rbSpace;
    final VoidCallback? today = onToday;

    if (agenda.isEmpty) {
      final Widget empty = Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          EmptyState(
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
          ),
          if (today != null) ...<Widget>[
            SizedBox(height: space.sm),
            TodayButton(onPressed: today),
          ],
        ],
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
    final SleepWindow? sleep = ref.watch(sleepWindowProvider);

    Category? categoryOf(Task task) {
      final String? id = task.categoryId;
      return id == null ? null : categories[id];
    }

    void reschedule(Task task) => unawaited(openTaskForm(context, task: task));

    Widget card(TimeBlock block, {bool compact = false}) => TimelineBlockCard(
      block: block,
      category: categoryOf(block.task),
      onOpen: () =>
          unawaited(context.push(AppRoutes.taskDetailPath(block.task.id))),
      onToggleDone: () => unawaited(toggleTaskDone(context, ref, block.task)),
      conflict: agenda.isConflict(block.task),
      pastBedtime: agenda.isPastBedtime(block.task),
      compact: compact,
      onReschedule: () => reschedule(block.task),
    );

    final bool wide =
        MediaQuery.textScalerOf(context).scale(1) <= _stackedTextScale &&
        MediaQuery.sizeOf(context).width >= RbSize.sideBySideMinWidth;

    final Map<String, TimeBlock> blockById = <String, TimeBlock>{
      for (final TimeBlock block in agenda.blocks) block.task.id: block,
    };
    // Baris timeline beserta menit mulainya, untuk menyisipkan jam tidur.
    final List<(int, Widget)> rows = <(int, Widget)>[];
    final Set<String> paired = <String>{};
    for (final TimeBlock block in agenda.blocks) {
      if (paired.contains(block.task.id)) {
        continue;
      }
      // Hanya kelompok berisi tepat dua blok yang berdampingan; lebih dari
      // itu terlalu sempit, jadi tetap berurutan.
      final List<String>? pair = wide
          ? agenda.conflictGroups
                .where(
                  (List<String> group) =>
                      group.length == 2 && group.contains(block.task.id),
                )
                .firstOrNull
          : null;
      final Widget child;
      if (pair == null) {
        child = card(block);
      } else {
        paired.addAll(pair);
        child = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: card(blockById[pair.first]!, compact: true)),
            SizedBox(width: space.xs),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: space.md),
                child: card(blockById[pair.last]!, compact: true),
              ),
            ),
          ],
        );
      }
      rows.add((
        block.startMinutes,
        TimelineRow(time: TaskLabels.time(block.start), child: child),
      ));
    }

    final Widget? todayButton = today == null
        ? null
        : TodayButton(onPressed: today);
    if (sleep != null) {
      final int bedtime = sleep.bedtimeMinutes;
      // Jam tidur lewat tengah malam (sebelum siang) berada di akhir hari.
      int index = rows.length;
      if (bedtime >= AppConstants.noonMinutes) {
        final int found = rows.indexWhere(
          ((int, Widget) row) => row.$1 >= bedtime,
        );
        if (found >= 0) {
          index = found;
        }
      }
      rows.insert(index, (
        bedtime,
        TimelineRow(
          time: TaskLabels.time(
            FloatingTime.formatTime(bedtime ~/ 60, bedtime % 60),
          ),
          child: SleepTimeRow(trailing: todayButton),
        ),
      ));
    }

    final EdgeInsets padding = EdgeInsets.fromLTRB(
      space.screenPadding,
      space.sm,
      space.screenPadding,
      space.xl,
    );
    final List<Widget> children = <Widget>[
      if (agenda.conflictGroups.isNotEmpty) ...<Widget>[
        ConflictBanner(
          count: agenda.conflictGroups.length,
          isToday: isToday,
          // Blok yang datang belakangan pada kelompok pertama.
          targetTitle: blockById[agenda.conflictGroups.first[1]]!.task.title,
          onReschedule: () =>
              reschedule(blockById[agenda.conflictGroups.first[1]]!.task),
        ),
        SizedBox(height: space.md),
      ],
      for (final (int, Widget) row in rows) row.$2,
      if (agenda.untimed.isNotEmpty) ...<Widget>[
        SizedBox(height: space.sm),
        Padding(
          padding: EdgeInsets.only(bottom: space.sm),
          child: Semantics(
            header: true,
            child: Text(AppTexts.scheduleAllDayTitle, style: text.h3),
          ),
        ),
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
              onReschedule: () => reschedule(task),
            ),
          ),
      ],
      // Tanpa baris "Waktu tidur", tombol "Hari ini" berdiri sendiri.
      if (sleep == null && todayButton != null)
        Align(alignment: AlignmentDirectional.centerEnd, child: todayButton),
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
