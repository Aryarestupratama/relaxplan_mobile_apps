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
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_actions.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_card.dart';
import 'package:relaxplan/features/tasks/ui/task_form_sheet.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Layar Tugas (SCR-P12, tampilan Daftar): tugas belum selesai di atas dan
/// grup "Selesai" yang terlipat. Mengetuk kartu membuka Detail tugas
/// (SCR-P11). Semua data dibaca dari basis data lokal, jadi layar bekerja
/// penuh tanpa internet (FR-P004, FR-P019).
class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.rbSpace;
    final AsyncValue<TaskListModel> list = ref.watch(taskListProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: AppTexts.back,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(RbIcons.back, color: context.rbColors.primary),
        ),
        title: Semantics(header: true, child: const Text(AppTexts.tasksTitle)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(RbIcons.add),
        label: const Text(AppTexts.addTask),
      ),
      body: list.when(
        // Data lokal tampil seketika; tidak ada spinner penuh layar
        // (Design bagian 4).
        loading: () => const SizedBox.shrink(),
        error: (Object error, StackTrace stackTrace) => Padding(
          padding: EdgeInsets.all(space.screenPadding),
          child: ErrorAlert(
            icon: RbIcons.errorField,
            message: AppTexts.errorGeneric,
            onRetry: () => ref.invalidate(tasksProvider),
          ),
        ),
        data: (TaskListModel model) {
          if (model.isEmpty) {
            return Center(
              child: EmptyState(
                icon: RbIcons.tasksEmpty,
                title: AppTexts.tasksEmptyTitle,
                message: AppTexts.tasksEmptyMessage,
                actionLabel: AppTexts.addTask,
                onAction: () => _openForm(context),
              ),
            );
          }
          return _TaskList(model: model);
        },
      ),
    );
  }
}

class _TaskList extends ConsumerWidget {
  const _TaskList({required this.model});

  final TaskListModel model;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.rbText;
    final space = context.rbSpace;
    final Map<String, Category> categories = ref.watch(categoryMapProvider);
    final DayClock clock = ref.watch(dayClockProvider);
    final DateTime now = ref.watch(clockProvider)();
    final Map<String, SubtaskProgress> progress = ref.watch(
      subtaskProgressProvider,
    );

    Widget card(Task task) {
      final String? categoryId = task.categoryId;
      return Padding(
        padding: EdgeInsets.only(bottom: space.cardGap),
        child: TaskCard(
          task: task,
          category: categoryId == null ? null : categories[categoryId],
          clock: clock,
          now: now,
          onToggleDone: () => _toggleDone(context, ref, task),
          subtaskProgress: progress[task.id],
          onOpen: () => context.push(AppRoutes.taskDetailPath(task.id)),
          onReschedule: () => _openForm(context, task: task),
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(
        space.screenPadding,
        space.sm,
        space.screenPadding,
        // Ruang agar tombol Tambah tugas tidak menutupi kartu terakhir.
        space.xxxl + RbSize.touchTarget,
      ),
      children: <Widget>[
        if (model.active.isNotEmpty) ...<Widget>[
          Padding(
            padding: EdgeInsets.only(bottom: space.sm),
            child: Semantics(
              header: true,
              child: Text(AppTexts.sectionActive, style: text.h3),
            ),
          ),
          for (final Task task in model.active) card(task),
        ],
        if (model.done.isNotEmpty)
          _DoneGroup(
            count: model.done.length,
            children: <Widget>[for (final Task task in model.done) card(task)],
          ),
      ],
    );
  }
}

/// Grup "Selesai" yang terlipat bawaan (FR-P008).
class _DoneGroup extends StatefulWidget {
  const _DoneGroup({required this.count, required this.children});

  final int count;
  final List<Widget> children;

  @override
  State<_DoneGroup> createState() => _DoneGroupState();
}

class _DoneGroupState extends State<_DoneGroup> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final String title = AppTexts.sectionDone(widget.count);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          button: true,
          expanded: _expanded,
          label: title,
          excludeSemantics: true,
          child: InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(title, style: context.rbText.h3)),
                  Icon(
                    _expanded ? RbIcons.collapse : RbIcons.expand,
                    color: colors.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_expanded) ...<Widget>[
          SizedBox(height: context.rbSpace.sm),
          ...widget.children,
        ],
      ],
    );
  }
}

Future<void> _openForm(BuildContext context, {Task? task}) async {
  final TaskFormOutcome? outcome = await showTaskFormSheet(context, task: task);
  if (outcome == null || !context.mounted) {
    return;
  }
  Snack.show(context, switch (outcome) {
    TaskFormOutcome.created => AppTexts.taskAdded,
    TaskFormOutcome.updated => AppTexts.taskUpdated,
    TaskFormOutcome.deleted => AppTexts.taskDeleted,
  });
}

Future<void> _toggleDone(BuildContext context, WidgetRef ref, Task task) async {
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
