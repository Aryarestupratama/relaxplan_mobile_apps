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
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/planner/state/plan_title_provider.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/subtask_add_field.dart';
import 'package:relaxplan/features/tasks/ui/subtask_row.dart';
import 'package:relaxplan/features/tasks/ui/task_form_sheet.dart';
import 'package:relaxplan/features/tasks/ui/task_detail_bottom_bar.dart';
import 'package:relaxplan/features/tasks/ui/task_detail_hero.dart';
import 'package:relaxplan/features/tasks/ui/task_detail_attachments.dart';
import 'package:relaxplan/features/tasks/ui/task_detail_notes.dart';
import 'package:relaxplan/features/tasks/ui/task_detail_when.dart';
import 'package:relaxplan/features/tasks/ui/task_overdue_row.dart';
import 'package:relaxplan/shared/widgets/app_confirm_dialog.dart';
import 'package:relaxplan/shared/widgets/app_motion.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/features/tasks/ui/task_form_parts.dart';

/// Detail tugas (SCR-P11; mockup 12): kepala (kategori, judul, "Bagian dari"),
/// baris info, checklist subtugas (FR-P005), catatan, lampiran, catatan belajar yang terhubung ke tugas, dan bilah bawah
/// "Mulai fokus" dengan tombol selesai. Status diubah lewat menu titik tiga di
/// bar atas. Semua data dibaca dari basis data lokal, jadi layar bekerja penuh
/// tanpa internet. "Ubah tugas" membuka formulir SCR-P10.
class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Task?> async = ref.watch(taskByIdProvider(taskId));
    final Task? task = async.value;

    return Scaffold(
      backgroundColor: context.rbColors.surfaceAlt,
      appBar: AppBar(
        backgroundColor: context.rbColors.card,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: AppTexts.back,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(RbIcons.back, color: context.rbColors.primary),
        ),
        actions: <Widget>[
          if (task != null) ...<Widget>[
            IconButton(
              key: const Key('task_detail_edit_button'),
              tooltip: AppTexts.editTask,
              onPressed: () => _openForm(context, task),
              icon: Icon(RbIcons.edit, color: context.rbColors.primary),
            ),
            _StatusMenu(task: task),
          ],
        ],
      ),
      bottomNavigationBar: task == null
          ? null
          : TaskDetailBottomBar(
              title: task.title,
              isDone: task.status == TaskStatus.done,
              onFocus: () =>
                  unawaited(context.push(AppRoutes.focusPath(taskId: task.id))),
              onToggleDone: () => unawaited(
                _changeStatus(
                  context,
                  ref,
                  task,
                  task.status == TaskStatus.done
                      ? TaskStatus.todo
                      : TaskStatus.done,
                ),
              ),
            ),
      body: async.when(
        // Data lokal tampil seketika; tanpa spinner penuh layar (Design 4).
        loading: () => const SizedBox.shrink(),
        error: (Object error, StackTrace stackTrace) => Padding(
          padding: EdgeInsets.all(context.rbSpace.screenPadding),
          child: ErrorAlert(
            icon: RbIcons.errorField,
            message: AppTexts.errorGeneric,
            onRetry: () => ref.invalidate(taskByIdProvider(taskId)),
          ),
        ),
        data: (Task? loaded) {
          if (loaded == null) {
            return Center(
              child: EmptyState(
                icon: RbIcons.tasksEmpty,
                title: AppTexts.taskNotFoundTitle,
                message: AppTexts.taskNotFoundMessage,
                actionLabel: AppTexts.back,
                onAction: () => Navigator.of(context).maybePop(),
              ),
            );
          }
          return _DetailBody(task: loaded);
        },
      ),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.rbText;
    final space = context.rbSpace;
    final Map<String, Category> categories = ref.watch(categoryMapProvider);
    final DayClock clock = ref.watch(dayClockProvider);
    final DateTime now = ref.watch(clockProvider)();
    final String? categoryId = task.categoryId;
    final String? planId = task.planId;
    final String? description = task.description?.trim();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ColoredBox(
            color: context.rbColors.card,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                space.screenPadding,
                space.sm,
                space.screenPadding,
                space.md,
              ),
              child: TaskDetailHero(
                task: task,
                category: categoryId == null ? null : categories[categoryId],
                planTitle: planId == null
                    ? null
                    : ref.watch(planTitleProvider(planId)).value,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              space.md,
              space.md,
              space.md,
              space.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TaskDetailInfo(task: task, now: now),
                TaskOverdueRow(
                  task: task,
                  clock: clock,
                  now: now,
                  onReschedule: () => _openForm(context, task),
                ),
                _SubtasksSection(taskId: task.id),
                if (description != null && description.isNotEmpty)
                  TaskFormGroup(
                    title: AppTexts.chipNote,
                    children: <Widget>[
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          space.lg,
                          space.xs,
                          space.lg,
                          space.md,
                        ),
                        child: Text(
                          description,
                          style: text.small.copyWith(
                            color: context.rbColors.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                TaskDetailAttachments(taskId: task.id),
                TaskDetailNotes(taskId: task.id),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Menu titik tiga di bar atas: mengubah status (Belum, Dikerjakan, Selesai).
class _StatusMenu extends ConsumerWidget {
  const _StatusMenu({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<int>(
      popUpAnimationStyle: appMenuMotion(context),
      shape: const RoundedRectangleBorder(borderRadius: RbRadius.card),
      key: const Key('task_detail_more_button'),
      tooltip: AppTexts.detailStatusMenu,
      icon: Icon(RbIcons.more, color: context.rbColors.primary),
      onSelected: (int next) =>
          unawaited(_changeStatus(context, ref, task, next)),
      itemBuilder: (BuildContext context) => <PopupMenuEntry<int>>[
        for (final (int, String) option in const <(int, String)>[
          (TaskStatus.todo, AppTexts.statusTodo),
          (TaskStatus.doing, AppTexts.statusDoing),
          (TaskStatus.done, AppTexts.statusDone),
        ])
          CheckedPopupMenuItem<int>(
            key: Key('task_detail_status_${option.$1}'),
            value: option.$1,
            checked: task.status == option.$1,
            child: Text(option.$2),
          ),
      ],
    );
  }
}

/// Bagian checklist: judul dengan batang kemajuan dan hitungan, daftar
/// subtugas (dipisah garis tipis; tekan lama untuk menghapus), dan "Tambah
/// subtugas" yang membuka isiannya (disembunyikan bila sudah mencapai batas).
class _SubtasksSection extends ConsumerStatefulWidget {
  const _SubtasksSection({required this.taskId});

  final String taskId;

  @override
  ConsumerState<_SubtasksSection> createState() => _SubtasksSectionState();
}

class _SubtasksSectionState extends ConsumerState<_SubtasksSection> {
  static const double _barWidth = 48;
  static const double _barHeight = 4;

  bool _adding = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String taskId = widget.taskId;
    final AsyncValue<List<Subtask>> async = ref.watch(
      subtasksOfTaskProvider(taskId),
    );

    return async.when(
      loading: () => const SizedBox.shrink(),
      error: (Object error, StackTrace stackTrace) => ErrorAlert(
        icon: RbIcons.errorField,
        message: AppTexts.errorGeneric,
        onRetry: () => ref.invalidate(subtasksOfTaskProvider(taskId)),
      ),
      data: (List<Subtask> subtasks) {
        final SubtaskProgress progress =
            SubtaskProgress.byTask(subtasks)[taskId] ??
            const SubtaskProgress(done: 0, total: 0);
        final bool atLimit =
            subtasks.length >= AppConstants.fallbackSubtasksMax;

        final EdgeInsets inset = EdgeInsets.symmetric(horizontal: space.lg);

        return TaskFormGroup(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(
                space.lg,
                space.md,
                space.lg,
                space.xs,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        AppTexts.subtasksTitle,
                        style: text.body.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  if (!progress.isEmpty) ...<Widget>[
                    ExcludeSemantics(
                      child: SizedBox(
                        width: _barWidth,
                        child: LinearProgressIndicator(
                          value: progress.done / progress.total,
                          minHeight: _barHeight,
                          borderRadius: RbRadius.pill,
                          color: colors.primary,
                          backgroundColor: colors.soft,
                        ),
                      ),
                    ),
                    SizedBox(width: space.sm),
                    Text(
                      '${progress.done}/${progress.total}',
                      style: text.small,
                    ),
                  ],
                ],
              ),
            ),
            if (subtasks.isEmpty)
              Padding(
                padding: inset,
                child: Text(AppTexts.subtasksEmpty, style: text.small),
              )
            else
              for (int i = 0; i < subtasks.length; i++) ...<Widget>[
                if (i > 0)
                  Divider(
                    height: RbSize.borderWidth,
                    indent: space.lg,
                    endIndent: space.lg,
                    color: colors.hairline,
                  ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: space.sm),
                  child: SubtaskRow(
                    key: ValueKey<String>(subtasks[i].id),
                    subtask: subtasks[i],
                    onToggle: () => _toggleSubtask(context, ref, subtasks[i]),
                    onDelete: () => _deleteSubtask(context, ref, subtasks[i]),
                  ),
                ),
              ],
            if (atLimit)
              Padding(
                padding: inset,
                child: Text(
                  AppTexts.subtaskLimitReached(
                    AppConstants.fallbackSubtasksMax,
                  ),
                  style: text.small,
                ),
              )
            else if (_adding)
              Padding(
                padding: EdgeInsets.all(space.md),
                child: SubtaskAddField(taskId: taskId),
              )
            else
              TaskFormAddRow(
                key: const Key('task_detail_add_subtask'),
                label: AppTexts.addSubtask,
                onTap: () => setState(() => _adding = true),
              ),
          ],
        );
      },
    );
  }
}

Future<void> _openForm(BuildContext context, Task task) async {
  final TaskFormOutcome? outcome = await showTaskFormSheet(context, task: task);
  if (outcome == null || !context.mounted) {
    return;
  }
  switch (outcome) {
    case TaskFormOutcome.created:
    case TaskFormOutcome.updated:
      Snack.show(context, AppTexts.taskUpdated);
    case TaskFormOutcome.deleted:
      // Snack hidup di ScaffoldMessenger aplikasi, jadi tetap tampil di
      // layar Tugas setelah detail ditutup.
      Snack.show(context, AppTexts.taskDeleted);
      unawaited(Navigator.of(context).maybePop());
  }
}

Future<void> _changeStatus(
  BuildContext context,
  WidgetRef ref,
  Task task,
  int next,
) async {
  if (next == task.status) {
    return;
  }
  final TaskActions actions = ref.read(taskActionsProvider);
  final int previous = task.status;
  final bool ok = await actions.setStatus(task.id, next);
  if (!context.mounted) {
    return;
  }
  if (!ok) {
    Snack.show(context, AppTexts.errorGeneric);
    return;
  }
  if (next == TaskStatus.done) {
    Snack.show(
      context,
      AppTexts.taskDoneSnack,
      actionLabel: AppTexts.undo,
      onAction: () => unawaited(actions.setStatus(task.id, previous)),
    );
  }
}

Future<void> _toggleSubtask(
  BuildContext context,
  WidgetRef ref,
  Subtask subtask,
) async {
  final bool ok = await ref
      .read(subtaskActionsProvider)
      .setDone(subtask.id, done: !subtask.done);
  if (!ok && context.mounted) {
    Snack.show(context, AppTexts.errorGeneric);
  }
}

Future<void> _deleteSubtask(
  BuildContext context,
  WidgetRef ref,
  Subtask subtask,
) async {
  final bool confirmed = await AppConfirmDialog.show(
    context,
    title: AppTexts.deleteSubtask(subtask.title),
    message: AppTexts.deleteSubtaskBody,
    confirmLabel: AppTexts.delete,
    destructive: true,
  );
  if (!confirmed || !context.mounted) {
    return;
  }
  final bool ok = await ref.read(subtaskActionsProvider).delete(subtask.id);
  if (!context.mounted) {
    return;
  }
  Snack.show(context, ok ? AppTexts.subtaskDeleted : AppTexts.errorGeneric);
}
