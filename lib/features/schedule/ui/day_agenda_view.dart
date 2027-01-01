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
import 'package:relaxplan/features/events/ui/event_form_sheet.dart';
import 'package:relaxplan/features/schedule/state/day_agenda.dart';
import 'package:relaxplan/features/schedule/ui/conflict_banner.dart';
import 'package:relaxplan/features/schedule/ui/schedule_event_row.dart';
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

/// Isi satu hari pada Jadwal (SCR-P24, SCR-P25; mockup 13 dan 18): ringkasan
/// bentrok, bagian "Seharian" (acara dan tugas tanpa jam mulai), lalu timeline
/// tugas dan acara berjam dengan blok "Waktu tidur". Hari tanpa isi
/// menampilkan keadaan kosong dengan aksi tambah (tanggal sudah terisi).
class DayAgendaView extends ConsumerWidget {
  const DayAgendaView({
    super.key,
    required this.agenda,
    this.embedded = false,
    this.isToday = false,
    this.onToday,
    this.events = const <EventReminder>[],
  });

  /// Acara pada hari ini: yang tanpa jam di "Seharian", sisanya di timeline.
  final List<EventReminder> events;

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
    final space = context.rbSpace;
    final VoidCallback? today = onToday;

    if (agenda.isEmpty && events.isEmpty) {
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

    Widget card(TimeBlock block) => TimelineBlockCard(
      key: Key('block_${block.task.id}'),
      task: block.task,
      time: TimelineBlockCard.rangeOf(block),
      category: categoryOf(block.task),
      onOpen: () =>
          unawaited(context.push(AppRoutes.taskDetailPath(block.task.id))),
      onToggleDone: () => unawaited(toggleTaskDone(context, ref, block.task)),
      conflict: agenda.isConflict(block.task),
      pastBedtime: agenda.isPastBedtime(block.task),
      onReschedule: () => reschedule(block.task),
      divider: false,
    );

    Widget eventRow(EventReminder event) => ScheduleEventRow(
      key: Key('schedule_event_${event.id}'),
      event: event,
      divider: false,
      onTap: () => unawaited(
        EventFormSheet.show(context, event: event, occurrence: agenda.date),
      ),
    );

    final Map<String, TimeBlock> blockById = <String, TimeBlock>{
      for (final TimeBlock block in agenda.blocks) block.task.id: block,
    };
    Widget slot(Widget child) => Padding(
      padding: EdgeInsets.only(bottom: space.cardGap),
      child: child,
    );

    // Blok yang bentrok satu kelompok berbagi satu kartu bertepi oranye.
    Widget group(List<TimeBlock> blocks) => slot(
      Stack(
        children: <Widget>[
          const Positioned.fill(
            left: RbSize.timelineTimeColumn,
            child: ScheduleCard(warning: true, child: SizedBox.expand()),
          ),
          Column(
            children: <Widget>[
              for (final TimeBlock block in blocks)
                TimelineRow(
                  time: TaskLabels.time(block.start),
                  child: card(block),
                ),
            ],
          ),
        ],
      ),
    );

    // Baris timeline beserta menit mulainya, untuk mengurutkan tugas, acara
    // berjam, dan jam tidur.
    final List<(int, Widget)> rows = <(int, Widget)>[];
    final Set<String> grouped = <String>{};
    for (final TimeBlock block in agenda.blocks) {
      if (grouped.contains(block.task.id)) {
        continue;
      }
      final List<String> ids = agenda.conflictGroups.firstWhere(
        (List<String> g) => g.contains(block.task.id),
        orElse: () => const <String>[],
      );
      if (ids.isEmpty) {
        rows.add((
          block.startMinutes,
          slot(
            TimelineRow(
              time: TaskLabels.time(block.start),
              child: ScheduleCard(child: card(block)),
            ),
          ),
        ));
        continue;
      }
      grouped.addAll(ids);
      rows.add((
        block.startMinutes,
        group(<TimeBlock>[
          for (final TimeBlock other in agenda.blocks)
            if (ids.contains(other.task.id)) other,
        ]),
      ));
    }
    final List<EventReminder> allDay = <EventReminder>[];
    for (final EventReminder event in events) {
      final String? start = event.startsAt;
      final ({int hour, int minute})? time = FloatingTime.parseTime(start);
      if (start == null || time == null) {
        allDay.add(event);
        continue;
      }
      final int minutes = time.hour * 60 + time.minute;
      final int found = rows.indexWhere(
        ((int, Widget) row) => row.$1 > minutes,
      );
      rows.insert(found < 0 ? rows.length : found, (
        minutes,
        slot(
          TimelineRow(
            time: TaskLabels.time(start),
            child: ScheduleCard(child: eventRow(event)),
          ),
        ),
      ));
    }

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
        Padding(
          padding: EdgeInsets.symmetric(vertical: space.sm),
          child: TimelineRow(
            time: TaskLabels.time(
              FloatingTime.formatTime(bedtime ~/ 60, bedtime % 60),
            ),
            child: const SleepTimeRow(),
          ),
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
        SizedBox(height: space.sm),
      ],
      if (allDay.isNotEmpty || agenda.untimed.isNotEmpty) ...<Widget>[
        for (final EventReminder event in allDay)
          slot(ScheduleCard(child: eventRow(event))),
        if (agenda.untimed.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: space.xs),
            child: Semantics(
              header: true,
              child: Text(AppTexts.eventAllDay, style: context.rbText.caption),
            ),
          ),
        for (final Task task in agenda.untimed)
          Padding(
            padding: EdgeInsets.only(top: space.cardGap),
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
        SizedBox(height: space.sm),
      ],
      for (final (int, Widget) row in rows) row.$2,
      if (today != null) ...<Widget>[
        SizedBox(height: space.sm),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TodayButton(onPressed: today),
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
