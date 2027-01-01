import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/events/ui/event_form_sheet.dart';
import 'package:relaxplan/features/schedule/state/day_agenda.dart';
import 'package:relaxplan/features/schedule/state/day_events.dart';
import 'package:relaxplan/features/schedule/ui/conflict_banner.dart';
import 'package:relaxplan/features/schedule/ui/schedule_event_row.dart';
import 'package:relaxplan/features/schedule/ui/timeline_block_card.dart';
import 'package:relaxplan/features/schedule/ui/timeline_row.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';

/// Daftar hari terpilih pada Jadwal bulan (SCR-P25, mockup 19): baris datar
/// tugas dan acara, lalu "Tambah tugas di hari ini". Ringkasan bentrok dan
/// penanda "Lewat jam tidur" tetap ada (FR-P022). Hari tanpa isi menampilkan
/// keadaan kosong dengan aksi tambah.
class MonthDayList extends ConsumerWidget {
  const MonthDayList({
    super.key,
    required this.agenda,
    required this.isToday,
    this.events = const <EventReminder>[],
  });

  /// Acara pada hari terpilih.
  final List<EventReminder> events;

  final DayAgenda agenda;
  final bool isToday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.rbSpace;

    void addTask() => unawaited(
      openTaskForm(
        context,
        prefill: TaskDraft(title: '', dueDate: agenda.date),
      ),
    );

    if (agenda.isEmpty && events.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: space.lg),
        child: EmptyState(
          icon: RbIcons.tasksEmpty,
          title: AppTexts.scheduleEmptyTitle,
          message: AppTexts.scheduleEmptyMessage,
          actionLabel: AppTexts.addTask,
          onAction: addTask,
        ),
      );
    }

    final Map<String, Category> categories = ref.watch(categoryMapProvider);
    final Map<String, TimeBlock> blockById = <String, TimeBlock>{
      for (final TimeBlock block in agenda.blocks) block.task.id: block,
    };

    void reschedule(Task task) => unawaited(openTaskForm(context, task: task));

    Widget row(Task task, {String? time}) {
      final String? categoryId = task.categoryId;
      return TimelineBlockCard(
        key: Key('month_task_${task.id}'),
        task: task,
        time: time,
        category: categoryId == null ? null : categories[categoryId],
        conflict: agenda.isConflict(task),
        pastBedtime: agenda.isPastBedtime(task),
        onOpen: () =>
            unawaited(context.push(AppRoutes.taskDetailPath(task.id))),
        onToggleDone: () => unawaited(toggleTaskDone(context, ref, task)),
        onReschedule: () => reschedule(task),
      );
    }

    Widget eventRow(EventReminder event) => ScheduleEventRow(
      key: Key('month_event_${event.id}'),
      event: event,
      onTap: () => unawaited(
        EventFormSheet.show(context, event: event, occurrence: agenda.date),
      ),
    );

    // Acara seharian di atas; tugas berjam dan acara berjam diurutkan menurut
    // jam mulai; tugas tanpa jam di bawah.
    final List<(int, Widget)> timed = <(int, Widget)>[
      for (final TimeBlock block in agenda.blocks)
        (
          block.startMinutes,
          row(block.task, time: TimelineBlockCard.rangeOf(block)),
        ),
      for (final EventReminder event in events)
        if (eventStartMinutes(event) case final int minutes)
          (minutes, eventRow(event)),
    ]..sort(((int, Widget) a, (int, Widget) b) => a.$1.compareTo(b.$1));

    return Padding(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.xs,
        space.screenPadding,
        space.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (agenda.conflictGroups.isNotEmpty) ...<Widget>[
            ConflictBanner(
              count: agenda.conflictGroups.length,
              isToday: isToday,
              // Blok yang datang belakangan pada kelompok pertama.
              targetTitle:
                  blockById[agenda.conflictGroups.first[1]]!.task.title,
              onReschedule: () =>
                  reschedule(blockById[agenda.conflictGroups.first[1]]!.task),
            ),
          ],
          SizedBox(height: space.xs),
          ScheduleCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final EventReminder event in events)
                  if (eventStartMinutes(event) == null) eventRow(event),
                for (final (int, Widget) item in timed) item.$2,
                for (final Task task in agenda.untimed) row(task),
              ],
            ),
          ),
          SizedBox(height: space.sm),
          TextButton.icon(
            key: const Key('month_add_task'),
            onPressed: addTask,
            style: TextButton.styleFrom(
              backgroundColor: context.rbColors.tint,
              foregroundColor: context.rbColors.primary,
              minimumSize: const Size(0, RbSize.touchTarget),
              alignment: AlignmentDirectional.centerStart,
              shape: const RoundedRectangleBorder(borderRadius: RbRadius.card),
            ),
            icon: const Icon(RbIcons.add, size: RbSize.iconSmall),
            label: Text(AppTexts.monthAddTask(isToday: isToday)),
          ),
        ],
      ),
    );
  }
}
