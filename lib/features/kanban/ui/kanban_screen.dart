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
import 'package:relaxplan/features/tasks/ui/task_meta_chips.dart';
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
  final PageController _pages = PageController(
    initialPage: 1,
    viewportFraction: 0.94,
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
      return Padding(
        padding: EdgeInsets.only(bottom: space.cardGap),
        child: SurfaceCard(
          onTap: () => context.push(AppRoutes.taskDetailPath(t.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(t.title, style: text.h3),
              SizedBox(height: space.sm),
              TaskMetaChips(
                task: t,
                category: categories[t.categoryId],
                clock: clock,
                now: now,
              ),
              if (p != null && !p.isEmpty) ...<Widget>[
                SizedBox(height: space.sm),
                ProgressBar(
                  value: p.fraction,
                  semanticsLabel: AppTexts.kanbanProgress(p.done, p.total),
                ),
                Text(
                  '${(p.fraction * 100).round()}% \u00b7 ${p.done}/${p.total}',
                  style: text.small,
                ),
              ],
              Align(
                alignment: Alignment.centerRight,
                child: Draggable<Task>(
                  data: t,
                  dragAnchorStrategy: (_, _, _) =>
                      Offset(_feedbackWidth / 2, 24),
                  feedback: _DragFeedback(title: t.title),
                  child: IconButton(
                    key: Key('kanban_handle_${t.id}'),
                    tooltip: AppTexts.kanbanMove(t.title),
                    onPressed: () => _move(t, categories[t.categoryId]),
                    icon: const Icon(
                      RbIcons.dragHandle,
                      size: RbSize.iconSmall,
                    ),
                  ),
                ),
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
        padding: EdgeInsets.fromLTRB(space.sm, 0, space.sm, space.xxxl),
        children: <Widget>[
          if (status == TaskStatus.doing) ...<Widget>[
            Row(
              children: <Widget>[
                const Icon(RbIcons.info, size: RbSize.iconSmall),
                SizedBox(width: space.sm),
                Expanded(
                  child: Text(
                    AppTexts.kanbanSuggested(tasks.length, kKanbanSoftLimit),
                    style: text.small,
                  ),
                ),
              ],
            ),
            SizedBox(height: space.sm),
            ProgressBar(
              value: (tasks.length / kKanbanSoftLimit).clamp(0.0, 1.0),
              semanticsLabel: AppTexts.kanbanSuggested(
                tasks.length,
                kKanbanSoftLimit,
              ),
            ),
            SizedBox(height: space.sm),
            SurfaceCard(
              color: colors.tint,
              child: Text(AppTexts.kanbanSoftNote, style: text.small),
            ),
            SizedBox(height: space.md),
          ],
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
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppTexts.viewKanbanLabel),
        actions: const <Widget>[
          ViewPickerButton(
            current: ScheduleView.week,
            highlight: ViewOption.kanban,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: space.screenPadding),
              child: Row(
                children: <Widget>[
                  for (int i = 0; i < _columns.length; i++)
                    Padding(
                      padding: EdgeInsets.only(right: space.sm),
                      child: DragTarget<Task>(
                        onWillAcceptWithDetails: (details) =>
                            details.data.status != _columns[i],
                        onAcceptWithDetails: (details) =>
                            unawaited(_changeStatus(details.data, _columns[i])),
                        builder: (context, candidates, rejected) =>
                            AnimatedContainer(
                              duration: RbMotion.resolve(
                                context,
                                RbMotion.feedback,
                              ),
                              curve: RbMotion.curve,
                              decoration: ShapeDecoration(
                                shape: StadiumBorder(
                                  side: BorderSide(
                                    width: 2,
                                    color: candidates.isEmpty
                                        ? Colors.transparent
                                        : colors.primary,
                                  ),
                                ),
                              ),
                              child: ChoiceChip(
                                key: Key('kanban_chip_${_columns[i]}'),
                                label: Text(
                                  '${_label(_columns[i])} ${of(_columns[i]).length}',
                                ),
                                selected: _index == i,
                                onSelected: (_) => _pages.animateToPage(
                                  i,
                                  duration: const Duration(milliseconds: 250),
                                  curve: Curves.easeOut,
                                ),
                              ),
                            ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(space.screenPadding),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(_title(_columns[_index]), style: text.h2),
                ),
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
