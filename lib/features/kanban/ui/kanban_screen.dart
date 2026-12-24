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
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/kanban/ui/move_task_sheet.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/state/view_option.dart';
import 'package:relaxplan/features/schedule/ui/view_picker_button.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/subtask_progress.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/inbox/ui/inbox_bell_button.dart';
import 'package:relaxplan/features/schedule/ui/schedule_search_field.dart';
import 'package:relaxplan/features/tasks/ui/priority_pill.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/progress_bar.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Batas saran tugas yang dikerjakan bersamaan; hanya saran lembut (OQ-P106).
const int kKanbanSoftLimit = 3;

/// Tampilan Kanban (mockup): satu kolom status per halaman. Kartu dipindah
/// dengan menyeret ikon pegangan ke chip kolom tujuan di atas (FR-P041,
/// TASK-P134), atau mengetuk pegangan untuk membuka sheet "Pindahkan tugas"
/// sebagai alternatif. Keduanya memakai status tugas yang sudah ada (belum,
/// dikerjakan, selesai).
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
  final List<GlobalKey> _chipKeys = List<GlobalKey>.generate(
    3,
    (_) => GlobalKey(),
  );
  int _index = 1;

  static const double _feedbackWidth = 220;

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

  static String _title(int status) => switch (status) {
    TaskStatus.todo => AppTexts.kanbanTodoTitle,
    TaskStatus.doing => AppTexts.kanbanDoingTitle,
    _ => AppTexts.kanbanDoneTitle,
  };

  void _goTo(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  /// Menjaga chip kolom aktif tetap terlihat pada layar sempit.
  void _onPage(int i) {
    setState(() => _index = i);
    final BuildContext? chip = _chipKeys[i].currentContext;
    if (chip != null) {
      unawaited(
        Scrollable.ensureVisible(
          chip,
          alignment: 0.5,
          duration: RbMotion.resolve(context, RbMotion.feedback),
        ),
      );
    }
  }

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
        child: SurfaceCard(
          borderColor: colors.hairline,
          padding: EdgeInsets.fromLTRB(space.lg, space.md, space.md, space.xs),
          onTap: () => context.push(AppRoutes.taskDetailPath(t.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(t.title, style: text.h3.copyWith(fontSize: 16)),
                  ),
                  SizedBox(width: space.sm),
                  PriorityPill(priority: t.priority),
                ],
              ),
              SizedBox(height: space.xs),
              Wrap(
                spacing: space.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  if (cat != null) ...<Widget>[
                    Container(
                      width: RbSize.categoryDot,
                      height: RbSize.categoryDot,
                      decoration: BoxDecoration(
                        color: colors.categoryDot(cat.colorKey),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Text(cat.name, style: text.small),
                  ],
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
                      style: text.small.copyWith(color: colors.warning),
                    )
                  else if (due != null && t.status != TaskStatus.done)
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
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  Draggable<Task>(
                    data: t,
                    dragAnchorStrategy: (_, _, _) =>
                        Offset(_feedbackWidth / 2, 24),
                    feedback: _DragFeedback(title: t.title),
                    child: IconButton(
                      key: Key('kanban_handle_${t.id}'),
                      tooltip: AppTexts.kanbanMove(t.title),
                      onPressed: () => _move(t, cat),
                      icon: const Icon(
                        RbIcons.dragHandle,
                        size: RbSize.iconSmall,
                      ),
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
            ],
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
            Padding(
              padding: EdgeInsets.symmetric(horizontal: space.screenPadding),
              child: const ScheduleSearchField(),
            ),
            SizedBox(height: space.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.only(left: space.screenPadding),
                    child: Row(
                      children: <Widget>[
                        for (int i = 0; i < _columns.length; i++)
                          Padding(
                            key: _chipKeys[i],
                            padding: EdgeInsets.only(right: space.sm),
                            child: DragTarget<Task>(
                              onWillAcceptWithDetails: (details) =>
                                  details.data.status != _columns[i],
                              onAcceptWithDetails: (details) => unawaited(
                                _changeStatus(details.data, _columns[i]),
                              ),
                              builder: (context, candidates, rejected) =>
                                  _ColumnChip(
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
                ),
                if (_index < _columns.length - 1)
                  IconButton(
                    tooltip: _label(_columns[_index + 1]),
                    onPressed: () => _goTo(_index + 1),
                    icon: const Icon(
                      RbIcons.chevronRight,
                      size: RbSize.iconSmall,
                    ),
                  ),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(space.screenPadding),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(_title(_columns[_index]), style: text.h2),
                    ),
                  ),
                  ExcludeSemantics(
                    child: Row(
                      children: <Widget>[
                        for (int i = 0; i < _columns.length; i++)
                          Container(
                            width: i == _index ? space.lg : space.sm,
                            height: space.sm,
                            margin: EdgeInsets.only(left: space.xs),
                            decoration: BoxDecoration(
                              color: i == _index
                                  ? colors.primary
                                  : colors.border,
                              borderRadius: RbRadius.pill,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: _onPage,
                children: <Widget>[for (final int s in _columns) page(s)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chip kolom: nama dan lencana jumlah; yang aktif bercentang.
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

  /// Ada kartu yang sedang diseret di atas chip.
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
        color: selected ? colors.softLavender : colors.card,
        shape: StadiumBorder(
          side: BorderSide(
            width: hovered ? RbSize.borderWidthSelected : RbSize.borderWidth,
            color: selected || hovered ? colors.primary : colors.hairline,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: space.lg),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (selected) ...<Widget>[
                    const Icon(RbIcons.check, size: RbSize.iconStatus),
                    SizedBox(width: space.sm),
                  ],
                  Text(
                    label,
                    style: text.small.copyWith(
                      color: colors.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: space.sm),
                  Container(
                    constraints: BoxConstraints(minWidth: space.xl),
                    padding: EdgeInsets.symmetric(horizontal: space.xs),
                    alignment: Alignment.center,
                    height: space.xl,
                    decoration: BoxDecoration(
                      color: selected ? colors.card : colors.softLavender,
                      borderRadius: RbRadius.pill,
                    ),
                    child: Text(
                      '$count',
                      style: text.caption.copyWith(color: colors.text),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu kecil yang mengikuti jari saat seret (hanya judul tugas).
class _DragFeedback extends StatelessWidget {
  const _DragFeedback({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SizedBox(
        width: _KanbanScreenState._feedbackWidth,
        child: SurfaceCard(
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.rbText.h3,
          ),
        ),
      ),
    );
  }
}
