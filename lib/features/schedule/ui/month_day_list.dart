import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/schedule/state/day_agenda.dart';
import 'package:relaxplan/features/schedule/ui/conflict_banner.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Daftar tugas hari terpilih pada Jadwal bulan (SCR-P25, mockup 14 dan 19):
/// satu kartu per tugas (rentang jam di atas judul, lalu kategori, "Dari AI"
/// dan prioritas sebagai teks bertanda ikon, kotak centang di kanan),
/// lalu tombol "Tambah tugas di hari ini". Bukan timeline seperti Jadwal
/// minggu. Ringkasan bentrok dan penanda "Lewat jam tidur" tetap ada
/// (FR-P022). Hari tanpa tugas menampilkan keadaan kosong dengan aksi tambah.
class MonthDayList extends ConsumerWidget {
  const MonthDayList({super.key, required this.agenda, required this.isToday});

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

    if (agenda.isEmpty) {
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

    Widget tile(Task task, {String? time}) {
      final String? categoryId = task.categoryId;
      return Padding(
        padding: EdgeInsets.only(bottom: space.cardGap),
        child: _DayTaskTile(
          task: task,
          category: categoryId == null ? null : categories[categoryId],
          time: time,
          conflict: agenda.isConflict(task),
          pastBedtime: agenda.isPastBedtime(task),
          onOpen: () =>
              unawaited(context.push(AppRoutes.taskDetailPath(task.id))),
          onToggleDone: () => unawaited(toggleTaskDone(context, ref, task)),
          onReschedule: () => reschedule(task),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.sm,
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
            SizedBox(height: space.md),
          ],
          for (final TimeBlock block in agenda.blocks)
            tile(
              block.task,
              time: block.end == null
                  ? TaskLabels.time(block.start)
                  : '${TaskLabels.time(block.start)} - '
                        '${TaskLabels.time(block.end!)}',
            ),
          for (final Task task in agenda.untimed) tile(task),
          OutlinedButton.icon(
            key: const Key('month_add_task'),
            onPressed: addTask,
            icon: const Icon(RbIcons.add, size: RbSize.iconSmall),
            label: Text(AppTexts.monthAddTask(isToday: isToday)),
          ),
        ],
      ),
    );
  }
}

class _DayTaskTile extends StatelessWidget {
  const _DayTaskTile({
    required this.task,
    required this.category,
    required this.time,
    required this.conflict,
    required this.pastBedtime,
    required this.onOpen,
    required this.onToggleDone,
    required this.onReschedule,
  });

  final Task task;
  final Category? category;

  /// Rentang jam ("08.00 - 09.30", hanya jam mulai bila tanpa selesai); null
  /// untuk tugas tanpa jam.
  final String? time;
  final bool conflict;
  final bool pastBedtime;
  final VoidCallback onOpen;
  final VoidCallback onToggleDone;
  final VoidCallback onReschedule;

  /// Satu keterangan polos: penanda kecil (titik atau ikon) dan teks.
  Widget _meta(
    BuildContext context, {
    required Widget leading,
    required String label,
    String? semanticsLabel,
  }) {
    final space = context.rbSpace;
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          leading,
          SizedBox(width: space.xs),
          Flexible(child: Text(label, style: context.rbText.small)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Category? cat = category;
    final String? clock = time;
    final bool isDone = task.status == TaskStatus.done;
    final TextStyle titleStyle = text.body.copyWith(
      fontWeight: FontWeight.w600,
    );

    return SurfaceCard(
      key: Key('month_task_${task.id}'),
      onTap: onOpen,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (clock != null) ...<Widget>[
                  Text(
                    clock,
                    style: text.caption.copyWith(color: colors.primary),
                  ),
                  SizedBox(height: space.xs),
                ],
                Text(
                  task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: isDone
                      ? titleStyle.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: colors.textSecondary,
                        )
                      : titleStyle,
                ),
                SizedBox(height: space.xs),
                Wrap(
                  spacing: space.sm,
                  runSpacing: space.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    _meta(
                      context,
                      leading: Container(
                        width: RbSize.categoryDot,
                        height: RbSize.categoryDot,
                        decoration: BoxDecoration(
                          color: cat == null
                              ? colors.textSecondary
                              : colors.categoryDot(cat.colorKey),
                          shape: BoxShape.circle,
                        ),
                      ),
                      label: cat?.name ?? AppTexts.noCategory,
                    ),
                    if (task.source == TaskSource.ai)
                      _meta(
                        context,
                        leading: Icon(
                          RbIcons.ai,
                          size: RbSize.iconTiny,
                          color: colors.primary,
                        ),
                        label: AppTexts.fromAi,
                      ),
                    _meta(
                      context,
                      leading: Icon(
                        RbIcons.flag,
                        size: RbSize.iconTiny,
                        color: colors.priorityStrip(task.priority),
                      ),
                      label: TaskLabels.priority(task.priority),
                      semanticsLabel: AppTexts.priorityChipSemantics(
                        TaskLabels.priority(task.priority),
                      ),
                    ),
                    if (conflict)
                      AppChip(
                        label: AppTexts.conflict,
                        icon: RbIcons.clock,
                        background: colors.surfaceAlt,
                        foreground: colors.warning,
                        semanticsLabel: AppTexts.conflictSemantics,
                        dense: true,
                      ),
                    if (pastBedtime)
                      AppChip(
                        label: AppTexts.pastBedtime,
                        icon: RbIcons.sleep,
                        background: colors.surfaceAlt,
                        foreground: colors.warning,
                        semanticsLabel: AppTexts.pastBedtimeSemantics,
                        dense: true,
                      ),
                  ],
                ),
                if (pastBedtime)
                  Semantics(
                    button: true,
                    label: AppTexts.rescheduleBlockSemantics(task.title),
                    excludeSemantics: true,
                    onTap: onReschedule,
                    child: TextButton(
                      key: Key('reschedule_${task.id}'),
                      onPressed: onReschedule,
                      child: const Text(AppTexts.rescheduleBlock),
                    ),
                  ),
              ],
            ),
          ),
          TaskCheckbox(
            checked: isDone,
            label: isDone
                ? AppTexts.markNotDone(task.title)
                : AppTexts.markDone(task.title),
            onChanged: onToggleDone,
          ),
        ],
      ),
    );
  }
}
