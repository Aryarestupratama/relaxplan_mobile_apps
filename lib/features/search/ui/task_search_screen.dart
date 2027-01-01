import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:relaxplan/features/search/data/task_search.dart';
import 'package:relaxplan/features/search/state/search_providers.dart';
import 'package:relaxplan/features/search/ui/search_result_list.dart';
import 'package:relaxplan/features/search/ui/search_widgets.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_list_model.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/priority_pill.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/task_group_card.dart';

/// Pencarian tugas dari tab Jadwal (mockup Pencarian Tugas): hanya tugas,
/// tanpa saringan jenis. Pencarian terakhir dipakai bersama Pencarian umum.
class TaskSearchScreen extends ConsumerStatefulWidget {
  const TaskSearchScreen({super.key});

  @override
  ConsumerState<TaskSearchScreen> createState() => _TaskSearchScreenState();
}

class _TaskSearchScreenState extends ConsumerState<TaskSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _use(String query) {
    _controller.text = query;
    setState(() => _query = query);
  }

  void _remember() => ref.read(recentSearchesProvider.notifier).add(_query);

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: RbRadius.pill,
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(
                space.sm,
                space.sm,
                space.screenPadding,
                space.sm,
              ),
              child: Row(
                children: <Widget>[
                  IconButton(
                    tooltip: AppTexts.back,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(RbIcons.back, color: context.rbColors.primary),
                  ),
                  SizedBox(width: space.sm),
                  Expanded(
                    child: Semantics(
                      label: AppTexts.searchFieldLabel,
                      child: TextField(
                        key: const Key('search_field'),
                        controller: _controller,
                        autofocus: true,
                        autocorrect: false,
                        textInputAction: TextInputAction.search,
                        inputFormatters: <TextInputFormatter>[
                          LengthLimitingTextInputFormatter(
                            AppConstants.searchQueryMaxChars,
                          ),
                        ],
                        onChanged: (String v) => setState(() => _query = v),
                        onSubmitted: (_) => _remember(),
                        decoration: InputDecoration(
                          hintText: AppTexts.searchOpen,
                          filled: true,
                          fillColor: context.rbColors.surfaceAlt,
                          border: _border(Colors.transparent),
                          enabledBorder: _border(Colors.transparent),
                          focusedBorder: _border(context.rbColors.border),
                          prefixIcon: const Icon(
                            RbIcons.search,
                            size: RbSize.iconSmall,
                          ),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  key: const Key('search_clear'),
                                  tooltip: AppTexts.searchClear,
                                  onPressed: () => _use(''),
                                  icon: const Icon(
                                    RbIcons.close,
                                    size: RbSize.iconSmall,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TaskSearch.terms(_query).isEmpty ? _recent() : _results(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recent() {
    final space = context.rbSpace;
    final List<String> recent = ref.watch(recentSearchesProvider);
    if (recent.isEmpty) {
      return const SizedBox.shrink();
    }
    return ListView(
      padding: EdgeInsets.all(space.screenPadding),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                AppTexts.searchRecent,
                style: context.rbText.h3.copyWith(fontSize: 16),
              ),
            ),
            TextButton(
              onPressed: ref.read(recentSearchesProvider.notifier).clear,
              child: const Text(AppTexts.delete),
            ),
          ],
        ),
        Wrap(
          spacing: space.sm,
          children: <Widget>[
            for (final String q in recent)
              SearchPill(label: q, icon: RbIcons.clock, onTap: () => _use(q)),
          ],
        ),
      ],
    );
  }

  Widget _results() {
    final space = context.rbSpace;
    return ref
        .watch(searchResultsProvider(_query))
        .when(
          loading: () => const SizedBox.shrink(),
          error: (Object error, StackTrace stackTrace) => SingleChildScrollView(
            padding: EdgeInsets.all(space.screenPadding),
            child: ErrorAlert(
              icon: RbIcons.errorField,
              message: AppTexts.errorGeneric,
              onRetry: () => ref.invalidate(tasksProvider),
            ),
          ),
          data: (TaskListModel model) {
            final List<Task> tasks = <Task>[...model.active, ...model.done];
            if (tasks.isEmpty) {
              return Center(
                child: SingleChildScrollView(
                  child: EmptyState(
                    icon: RbIcons.search,
                    title: AppTexts.searchEmptyTitle,
                    message: AppTexts.searchEmptyMessage,
                    actionLabel: AppTexts.searchAddTask,
                    onAction: () => openTaskForm(
                      context,
                      prefill: TaskDraft(title: _query.trim()),
                    ),
                  ),
                ),
              );
            }
            return ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                space.screenPadding,
                space.sm,
                space.screenPadding,
                space.xxxl,
              ),
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.only(bottom: space.md),
                  child: Semantics(
                    header: true,
                    child: Text(
                      '${AppTexts.tasksTitle} (${tasks.length})',
                      style: context.rbText.h3.copyWith(fontSize: 16),
                    ),
                  ),
                ),
                TaskGroupCard(
                  children: <Widget>[for (final Task t in tasks) _row(t)],
                ),
              ],
            );
          },
        );
  }

  Widget _row(Task task) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final DayClock clock = ref.watch(dayClockProvider);
    final DateTime now = ref.watch(clockProvider)();
    final Category? cat = ref.watch(categoryMapProvider)[task.categoryId];
    final bool done = task.status == TaskStatus.done;
    final String? overdue = TaskLabels.taskOverdue(
      task,
      clock: clock,
      now: now,
    );
    final String? due = task.dueDate;
    final String? when =
        overdue ??
        (due == null
            ? null
            : due == clock.displayDate(now)
            ? TaskLabels.due(
                dueDate: due,
                dueTime: task.dueTime,
                clock: clock,
                now: now,
              )
            : TaskLabels.dayShort(due));
    final Widget title = HighlightedText(
      task.title,
      TaskSearch.terms(_query),
      text.body.copyWith(decoration: done ? TextDecoration.lineThrough : null),
    );
    final Widget priority = PriorityPill(priority: task.priority, filled: true);
    // Teks besar: pil turun ke bawah judul agar judul tidak menyempit.
    final bool stack = MediaQuery.textScalerOf(context).scale(16) >= 24;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () {
          _remember();
          context.push(AppRoutes.taskDetailPath(task.id));
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(space.xs, space.xs, space.md, space.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TaskCheckbox(
                checked: done,
                label: done
                    ? AppTexts.markNotDone(task.title)
                    : AppTexts.markDone(task.title),
                onChanged: () => unawaited(toggleTaskDone(context, ref, task)),
              ),
              SizedBox(width: space.xs),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: space.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (stack) ...<Widget>[title, priority] else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(child: title),
                            SizedBox(width: space.sm),
                            priority,
                          ],
                        ),
                      SizedBox(height: space.xs),
                      Wrap(
                        spacing: space.md,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          if (when != null)
                            Text(
                              when,
                              style: overdue == null
                                  ? text.small
                                  : text.small.copyWith(color: colors.warning),
                            ),
                          if (cat != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Container(
                                  width: RbSize.categoryDot,
                                  height: RbSize.categoryDot,
                                  decoration: BoxDecoration(
                                    color: colors.categoryDot(cat.colorKey),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                SizedBox(width: space.xs),
                                Flexible(
                                  child: Text(cat.name, style: text.small),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
