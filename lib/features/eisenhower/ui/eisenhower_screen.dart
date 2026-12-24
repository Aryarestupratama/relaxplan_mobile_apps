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
import 'package:relaxplan/features/eisenhower/state/assessment_actions.dart';
import 'package:relaxplan/features/eisenhower/state/quadrant.dart';
import 'package:relaxplan/features/eisenhower/ui/move_quadrant_sheet.dart';
import 'package:relaxplan/features/eisenhower/ui/importance_sheet.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/state/view_option.dart';
import 'package:relaxplan/features/schedule/ui/view_picker_button.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/inbox/ui/inbox_bell_button.dart';
import 'package:relaxplan/features/schedule/ui/schedule_search_field.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Tampilan Eisenhower (mockup 29): peta mini empat kuadran dan satu kuadran
/// per halaman. Kartu dipindah dengan menyeret ikon pegangan ke kartu kuadran
/// tujuan di peta mini, atau mengetuk pegangan untuk sheet "Pindahkan tugas"
/// sebagai alternatif (FR-P040b, TASK-P133). Memindah menyimpan penilaian dan
/// prioritas turunan, bukan tenggat.
class EisenhowerScreen extends ConsumerStatefulWidget {
  const EisenhowerScreen({super.key});

  @override
  ConsumerState<EisenhowerScreen> createState() => _EisenhowerScreenState();
}

class _EisenhowerScreenState extends ConsumerState<EisenhowerScreen> {
  final PageController _pages = PageController();
  int _index = 0;

  static const double _feedbackWidth = 220;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  static String _name(Quadrant q) => quadrantName(q);
  static String _hint(Quadrant q) => quadrantHint(q);
  static IconData _icon(Quadrant q) => quadrantIcon(q);

  Future<void> _move(Task task, Quadrant current, Category? category) async {
    final Quadrant? target = await showMoveQuadrantSheet(
      context,
      task: task,
      current: current,
      category: category,
    );
    if (target == null || !mounted) {
      return;
    }
    await _moveTo(task, target);
  }

  /// Menyimpan penilaian kuadran tujuan (sheet maupun seret).
  Future<void> _moveTo(Task task, Quadrant target) async {
    final bool ok = await ref
        .read(assessmentActionsProvider)
        .moveToQuadrant(task.id, target);
    if (!mounted) {
      return;
    }
    Snack.show(
      context,
      ok ? AppTexts.quadrantMoved(quadrantName(target)) : AppTexts.errorGeneric,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final text = context.rbText;
    final clock = ref.watch(dayClockProvider);
    final DateTime now = ref.watch(clockProvider)();
    final Map<String, Category> categories = ref.watch(categoryMapProvider);
    final List<Task> all = (ref.watch(tasksProvider).value ?? <Task>[])
        .where((Task t) => t.status != TaskStatus.done)
        .toList();
    final Map<Quadrant, List<Task>> groups = <Quadrant, List<Task>>{
      for (final Quadrant q in Quadrant.values) q: <Task>[],
    };
    for (final Task t in all) {
      groups[quadrantOf(t, clock: clock, now: now)]!.add(t);
    }
    final Map<Quadrant, Color> tint = <Quadrant, Color>{
      Quadrant.doNow: colors.softPeach,
      Quadrant.schedule: colors.softLavender,
      Quadrant.quick: colors.softSky,
      Quadrant.reduce: colors.surfaceAlt,
    };
    final Quadrant current = Quadrant.values[_index];

    Widget mini(Quadrant q) => Expanded(
      child: Padding(
        padding: EdgeInsets.all(space.sm / 2),
        child: DragTarget<Task>(
          onWillAcceptWithDetails: (DragTargetDetails<Task> d) =>
              quadrantOf(d.data, clock: clock, now: now) != q,
          onAcceptWithDetails: (DragTargetDetails<Task> d) =>
              unawaited(_moveTo(d.data, q)),
          builder: (BuildContext context, List<Task?> candidates, _) =>
              Semantics(
                button: true,
                selected: q == current,
                child: SurfaceCard(
                  key: Key('quadrant_${q.name}'),
                  borderColor: candidates.isNotEmpty || q == current
                      ? colors.primary
                      : colors.hairline,
                  padding: EdgeInsets.all(space.md),
                  onTap: () => _pages.animateToPage(
                    q.index,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            padding: EdgeInsets.all(space.xs + 2),
                            decoration: BoxDecoration(
                              color: tint[q],
                              borderRadius: RbRadius.input,
                            ),
                            child: Icon(_icon(q), size: RbSize.iconSmall),
                          ),
                          const Spacer(),
                          if (q == current) ...<Widget>[
                            const Icon(RbIcons.check, size: RbSize.iconStatus),
                            SizedBox(width: space.sm),
                          ],
                          Text('${groups[q]!.length}', style: text.h3),
                        ],
                      ),
                      SizedBox(height: space.xs),
                      Text(
                        q == Quadrant.quick
                            ? AppTexts.quadrantQuickCard
                            : _name(q),
                        semanticsLabel: _name(q),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.small.copyWith(
                          color: colors.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ),
      ),
    );

    Widget row(Task t) => _TaskRow(
      task: t,
      category: categories[t.categoryId],
      clock: clock,
      now: now,
      onToggleDone: () => toggleTaskDone(context, ref, t),
      onOpen: () => context.push(AppRoutes.taskDetailPath(t.id)),
      onReschedule: () => openTaskForm(context, task: t),
      handle: Draggable<Task>(
        data: t,
        dragAnchorStrategy: (_, _, _) => Offset(_feedbackWidth / 2, 24),
        feedback: _DragFeedback(title: t.title),
        child: IconButton(
          key: Key('eisenhower_handle_${t.id}'),
          tooltip: AppTexts.quadrantMove(t.title),
          onPressed: () => _move(
            t,
            quadrantOf(t, clock: clock, now: now),
            categories[t.categoryId],
          ),
          icon: const Icon(RbIcons.dragHandle, size: RbSize.iconSmall),
        ),
      ),
    );

    Widget page(Quadrant q) {
      final List<Task> tasks = groups[q]!;
      return ListView(
        key: Key('quadrant_page_${q.name}'),
        padding: EdgeInsets.fromLTRB(
          space.screenPadding,
          0,
          space.screenPadding,
          space.xxxl,
        ),
        children: <Widget>[
          for (final Task t in tasks) row(t),
          TextButton.icon(
            onPressed: () => openTaskForm(
              context,
              prefill: TaskDraft(
                title: '',
                priority: q == Quadrant.reduce || q == Quadrant.quick
                    ? TaskPriority.low
                    : TaskPriority.high,
              ),
            ),
            icon: const Icon(RbIcons.add, size: RbSize.iconSmall),
            label: Text(AppTexts.quadrantAdd(_name(q))),
          ),
          if (q == Quadrant.doNow && tasks.length >= 3)
            Padding(
              padding: EdgeInsets.only(top: space.md),
              child: SurfaceCard(
                color: colors.tint,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Icon(RbIcons.ai, size: RbSize.iconSmall),
                        SizedBox(width: space.sm),
                        Text(AppTexts.heavyDayTitle, style: text.h3),
                      ],
                    ),
                    Text(AppTexts.heavyDayBody(2), style: text.small),
                    SizedBox(height: space.sm),
                    OutlinedButton(
                      onPressed: () =>
                          Snack.show(context, AppTexts.settingsSoon),
                      child: const Text(AppTexts.heavyDayAction),
                    ),
                  ],
                ),
              ),
            ),
          TextButton(
            key: const Key('open_importance'),
            onPressed: () => showImportanceSheet(context),
            child: const Text(AppTexts.importanceOpen),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text(AppTexts.eisenhowerTitle),
        actions: const <Widget>[
          ViewPickerButton(
            current: ScheduleView.week,
            highlight: ViewOption.eisenhower,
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
              child: Column(
                children: <Widget>[
                  const ScheduleSearchField(),
                  SizedBox(height: space.md),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        mini(Quadrant.doNow),
                        mini(Quadrant.schedule),
                      ],
                    ),
                  ),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        mini(Quadrant.quick),
                        mini(Quadrant.reduce),
                      ],
                    ),
                  ),
                  SizedBox(height: space.md),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Semantics(
                          header: true,
                          liveRegion: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(_name(current), style: text.h2),
                              Text(_hint(current), style: text.small),
                            ],
                          ),
                        ),
                      ),
                      ExcludeSemantics(
                        child: Row(
                          children: <Widget>[
                            for (final Quadrant q in Quadrant.values)
                              Container(
                                width: q == current ? space.lg : space.sm,
                                height: space.sm,
                                margin: EdgeInsets.only(left: space.sm / 2),
                                decoration: BoxDecoration(
                                  color: q == current
                                      ? colors.primary
                                      : colors.border,
                                  borderRadius: BorderRadius.circular(space.sm),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: space.md),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (int i) => setState(() => _index = i),
                children: <Widget>[
                  for (final Quadrant q in Quadrant.values) page(q),
                ],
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
        width: _EisenhowerScreenState._feedbackWidth,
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

/// Baris tugas datar: judul dan pil prioritas, lalu tenggat, kategori, dan
/// "Geser" untuk tugas terlambat. Pegangan pindah di kanan.
class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.category,
    required this.clock,
    required this.now,
    required this.onToggleDone,
    required this.onOpen,
    required this.onReschedule,
    required this.handle,
  });

  final Task task;
  final Category? category;
  final DayClock clock;
  final DateTime now;
  final VoidCallback onToggleDone;
  final VoidCallback onOpen;
  final VoidCallback onReschedule;
  final Widget handle;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Category? cat = category;
    final String? due = task.dueDate;
    final String? overdue = TaskLabels.taskOverdue(
      task,
      clock: clock,
      now: now,
    );
    final TextStyle late = text.small.copyWith(
      color: colors.warning,
      fontWeight: FontWeight.w600,
    );
    final Widget title = Text(task.title, style: text.h3.copyWith(fontSize: 16));
    final Widget priority = Semantics(
      label: AppTexts.homePriorityLabel(TaskLabels.priority(task.priority)),
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: space.sm, vertical: space.xs),
        decoration: BoxDecoration(
          border: Border.all(color: colors.hairline),
          borderRadius: RbRadius.pill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              RbIcons.flagFilled,
              size: RbSize.iconStatus,
              color: colors.priorityStrip(task.priority),
            ),
            SizedBox(width: space.xs),
            Text(TaskLabels.priority(task.priority), style: text.caption),
          ],
        ),
      ),
    );
    // Teks besar: pil turun ke bawah judul agar judul tidak menyempit.
    final bool stack = MediaQuery.textScalerOf(context).scale(16) >= 24;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.hairline)),
      ),
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: space.sm),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    TaskCheckbox(
                      checked: false,
                      label: AppTexts.markDone(task.title),
                      onChanged: onToggleDone,
                    ),
                    SizedBox(width: space.xs),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: space.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            if (stack) ...<Widget>[
                              title,
                              priority,
                            ] else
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
                              spacing: space.sm,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                if (overdue != null) ...<Widget>[
                                  Icon(
                                    RbIcons.clock,
                                    size: RbSize.iconStatus,
                                    color: colors.warning,
                                  ),
                                  Text(overdue, style: late),
                                ] else if (due != null)
                                  Text(
                                    TaskLabels.due(
                                      dueDate: due,
                                      dueTime: task.dueTime,
                                      clock: clock,
                                      now: now,
                                    ),
                                    style: text.small,
                                  ),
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
                                if (overdue != null)
                                  Semantics(
                                    label: AppTexts.homeRescheduleSemantics(
                                      task.title,
                                    ),
                                    button: true,
                                    excludeSemantics: true,
                                    onTap: onReschedule,
                                    child: TextButton(
                                      onPressed: onReschedule,
                                      child: const Text(
                                        AppTexts.homeReschedule,
                                      ),
                                    ),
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
              handle,
            ],
          ),
        ),
      ),
    );
  }
}
