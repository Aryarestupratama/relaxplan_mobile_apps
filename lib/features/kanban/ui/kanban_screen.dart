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
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/inbox/ui/inbox_bell_button.dart';
import 'package:relaxplan/features/kanban/ui/move_task_sheet.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/state/view_option.dart';
import 'package:relaxplan/features/schedule/ui/search_action_button.dart';
import 'package:relaxplan/features/schedule/ui/view_picker_button.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/priority_pill.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/hold_to_drag.dart';
import 'package:relaxplan/shared/widgets/progress_bar.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Batas saran tugas yang dikerjakan bersamaan; hanya saran lembut (OQ-P106).
const int kKanbanSoftLimit = 3;

/// Tampilan Kanban (mockup): satu kolom status per halaman. Kartu dipindah
/// dengan tekan lama lalu seret ke tab kolom tujuan (FR-P041, TASK-P134), atau
/// lewat tombol titik tiga yang membuka sheet "Pindahkan tugas".
class KanbanScreen extends ConsumerStatefulWidget {
  const KanbanScreen({super.key});

  @override
  ConsumerState<KanbanScreen> createState() => _KanbanScreenState();
}

class _KanbanScreenState extends ConsumerState<KanbanScreen> {
  static const List<int> _columns = <int>[
    TaskStatus.todo,
    TaskStatus.doing,
    TaskStatus.done,
  ];
  final PageController _pages = PageController(initialPage: 1);
  int _index = 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  static String _label(int status) => switch (status) {
    TaskStatus.todo => AppTexts.kanbanTodo,
    TaskStatus.doing => AppTexts.kanbanDoing,
    _ => AppTexts.kanbanDone,
  };

  void _goTo(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  Future<void> _move(Task task, Category? category) async {
    final MoveChoice? choice = await showMoveTaskSheet(
      context,
      task: task,
      category: category,
    );
    if (choice == null || !mounted) {
      return;
    }
    await _changeStatus(
      task,
      choice.status,
      finishSubtasks: choice.finishSubtasks,
    );
  }

  /// Mengubah status tugas (sheet maupun seret). Selesai mengisi
  /// `completed_at`, kolom lain mengosongkannya (aturan di repository).
  Future<void> _changeStatus(
    Task task,
    int status, {
    bool finishSubtasks = false,
  }) async {
    final actions = ref.read(taskActionsProvider);
    final int previous = task.status;
    final bool ok = await actions.setStatus(task.id, status);
    if (!mounted) {
      return;
    }
    if (!ok) {
      Snack.show(context, AppTexts.errorGeneric);
      return;
    }
    if (finishSubtasks) {
      final subActions = ref.read(subtaskActionsProvider);
      final List<Subtask> subs =
          ref.read(subtasksOfTaskProvider(task.id)).value ?? <Subtask>[];
      for (final Subtask sub in subs.where((Subtask s) => !s.done)) {
        await subActions.setDone(sub.id, done: true);
      }
    }
    if (status == TaskStatus.done && mounted) {
      Snack.show(
        context,
        AppTexts.taskDoneSnack,
        success: true,
        actionLabel: AppTexts.undo,
        onAction: () => unawaited(actions.setStatus(task.id, previous)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final text = context.rbText;
    final clock = ref.watch(dayClockProvider);
    final DateTime now = ref.watch(clockProvider)();
    final Map<String, Category> categories = ref.watch(categoryMapProvider);
    final Map<String, SubtaskProgress> progress = ref.watch(
      subtaskProgressProvider,
    );
    final List<Task> all = ref.watch(tasksProvider).value ?? <Task>[];
    List<Task> of(int s) => all.where((Task t) => t.status == s).toList();

    Widget card(Task t) {
      final SubtaskProgress? p = progress[t.id];
      final Category? cat = categories[t.categoryId];
      final String? due = t.dueDate;
      final String? overdue = TaskLabels.taskOverdue(t, clock: clock, now: now);
      return Padding(
        padding: EdgeInsets.only(bottom: space.cardGap),
        child: HoldToDrag(
          key: Key('kanban_handle_${t.id}'),
          task: t,
          actionLabel: AppTexts.kanbanMove(t.title),
          onHold: () => _move(t, cat),
          child: SurfaceCard(
            borderColor: colors.hairline,
            padding: EdgeInsets.fromLTRB(
              space.lg,
              space.xs,
              space.xs,
              space.lg,
            ),
            onTap: () => context.push(AppRoutes.taskDetailPath(t.id)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        t.title,
                        style: text.h3.copyWith(fontSize: 16),
                      ),
                    ),
                    IconButton(
                      key: Key('kanban_more_${t.id}'),
                      tooltip: AppTexts.kanbanMore(t.title),
                      onPressed: () => _move(t, cat),
                      icon: const Icon(RbIcons.more, size: RbSize.iconSmall),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.only(right: space.sm),
                  child: Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Wrap(
                              spacing: space.sm,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                if (cat != null)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Container(
                                        width: RbSize.categoryDot,
                                        height: RbSize.categoryDot,
                                        decoration: BoxDecoration(
                                          color: colors.categoryDot(
                                            cat.colorKey,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      SizedBox(width: space.xs),
                                      Flexible(
                                        child: Text(
                                          cat.name,
                                          style: text.small,
                                        ),
                                      ),
                                    ],
                                  ),
                                if (t.source == TaskSource.ai)
                                  Icon(
                                    RbIcons.ai,
                                    size: RbSize.iconStatus,
                                    color: colors.primary,
                                    semanticLabel: AppTexts.fromAi,
                                  ),
                                if (overdue != null)
                                  Text(
                                    overdue,
                                    style: text.small.copyWith(
                                      color: colors.warning,
                                    ),
                                  )
                                else if (due != null &&
                                    t.status != TaskStatus.done)
                                  Text(
                                    TaskLabels.due(
                                      dueDate: due,
                                      dueTime: t.dueTime,
                                      clock: clock,
                                      now: now,
                                    ),
                                    style: text.small,
                                  ),
                              ],
                            ),
                          ),
                          PriorityPill(priority: t.priority, filled: true),
                        ],
                      ),
                      if (p != null && !p.isEmpty) ...<Widget>[
                        SizedBox(height: space.md),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: ProgressBar(
                                value: p.fraction,
                                semanticsLabel: AppTexts.kanbanProgress(
                                  p.done,
                                  p.total,
                                ),
                              ),
                            ),
                            SizedBox(width: space.sm),
                            Text(
                              '${(p.fraction * 100).round()}%',
                              style: text.caption.copyWith(color: colors.text),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget page(int status) {
      final List<Task> tasks = of(status);
      return ListView(
        key: Key('kanban_page_$status'),
        padding: EdgeInsets.fromLTRB(
          space.screenPadding,
          0,
          space.screenPadding,
          space.xxxl,
        ),
        children: <Widget>[
          for (final Task t in tasks) card(t),
          if (tasks.isEmpty)
            SurfaceCard(
              color: colors.surfaceAlt,
              child: Center(
                child: Text(AppTexts.kanbanEmpty, style: text.small),
              ),
            ),
          TextButton.icon(
            onPressed: () =>
                openTaskForm(context, prefill: const TaskDraft(title: '')),
            icon: const Icon(RbIcons.add, size: RbSize.iconSmall),
            label: const Text(AppTexts.kanbanAdd),
          ),
          if (status == TaskStatus.doing &&
              tasks.length > kKanbanSoftLimit) ...<Widget>[
            Text(
              AppTexts.kanbanSuggested(tasks.length, kKanbanSoftLimit),
              style: text.small,
            ),
            SizedBox(height: space.sm),
            SurfaceCard(
              color: colors.tint,
              child: Text(AppTexts.kanbanSoftNote, style: text.small),
            ),
          ],
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text(AppTexts.viewKanbanLabel),
        actions: const <Widget>[
          SearchActionButton(),
          ViewPickerButton(
            current: ScheduleView.week,
            highlight: ViewOption.kanban,
            plain: true,
          ),
          InboxBellButton(),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Container(
              margin: EdgeInsets.fromLTRB(
                space.screenPadding,
                space.sm,
                space.screenPadding,
                space.lg,
              ),
              padding: EdgeInsets.all(space.xs),
              decoration: BoxDecoration(
                color: colors.surfaceAlt,
                borderRadius: RbRadius.pill,
              ),
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < _columns.length; i++)
                    Expanded(
                      child: DragTarget<Task>(
                        onWillAcceptWithDetails: (details) =>
                            details.data.status != _columns[i],
                        onAcceptWithDetails: (details) =>
                            unawaited(_changeStatus(details.data, _columns[i])),
                        builder: (context, candidates, rejected) => _ColumnChip(
                          key: Key('kanban_chip_${_columns[i]}'),
                          label: _label(_columns[i]),
                          count: of(_columns[i]).length,
                          selected: _index == i,
                          hovered: candidates.isNotEmpty,
                          onTap: () => _goTo(i),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (int i) => setState(() => _index = i),
                children: <Widget>[for (final int s in _columns) page(s)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tab kolom: nama dan lencana jumlah; yang aktif berlatar putih.
class _ColumnChip extends StatelessWidget {
  const _ColumnChip({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.hovered,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;

  /// Ada kartu yang sedang diseret di atas tab.
  final bool hovered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final text = context.rbText;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.card : Colors.transparent,
        shape: StadiumBorder(
          side: hovered
              ? BorderSide(
                  width: RbSize.borderWidthSelected,
                  color: colors.primary,
                )
              : BorderSide.none,
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: space.sm),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        label,
                        style: text.small.copyWith(
                          color: colors.text,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: space.xs),
                      Container(
                        constraints: BoxConstraints(minWidth: space.xl),
                        padding: EdgeInsets.symmetric(horizontal: space.xs),
                        decoration: BoxDecoration(
                          color: selected ? colors.soft : null,
                          borderRadius: RbRadius.pill,
                        ),
                        child: Text(
                          '$count',
                          textAlign: TextAlign.center,
                          style: text.caption.copyWith(color: colors.text),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
