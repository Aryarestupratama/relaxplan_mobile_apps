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
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/eisenhower/state/quadrant.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/data/task_draft.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/features/tasks/ui/task_meta_chips.dart';
import 'package:relaxplan/features/tasks/ui/task_screen_actions.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Tampilan Eisenhower (mockup 29): peta mini empat kuadran dan satu kuadran
/// per halaman. Hanya tampilan: pindah kuadran dengan seret belum ada.
class EisenhowerScreen extends ConsumerStatefulWidget {
  const EisenhowerScreen({super.key});

  @override
  ConsumerState<EisenhowerScreen> createState() => _EisenhowerScreenState();
}

class _EisenhowerScreenState extends ConsumerState<EisenhowerScreen> {
  final PageController _pages = PageController(viewportFraction: 0.94);
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  static String _name(Quadrant q) => switch (q) {
    Quadrant.doNow => AppTexts.quadrantDoNowName,
    Quadrant.schedule => AppTexts.quadrantSchedule,
    Quadrant.quick => AppTexts.quadrantQuickName,
    Quadrant.reduce => AppTexts.quadrantReduce,
  };

  static String _hint(Quadrant q) => switch (q) {
    Quadrant.doNow => AppTexts.quadrantDoNowHint,
    Quadrant.schedule => AppTexts.quadrantScheduleHint,
    Quadrant.quick => AppTexts.quadrantQuickHint,
    Quadrant.reduce => AppTexts.quadrantReduceHint,
  };

  static IconData _icon(Quadrant q) => switch (q) {
    Quadrant.doNow => RbIcons.quadrantDo,
    Quadrant.schedule => RbIcons.calendar,
    Quadrant.quick => RbIcons.quadrantQuick,
    Quadrant.reduce => RbIcons.quadrantReduce,
  };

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
        child: Semantics(
          button: true,
          selected: q == current,
          child: SurfaceCard(
            key: Key('quadrant_${q.name}'),
            color: tint[q],
            borderColor: q == current ? colors.primary : null,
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
                    Icon(_icon(q), size: RbSize.iconSmall),
                    const Spacer(),
                    if (q == current)
                      const Icon(RbIcons.ruleMet, size: RbSize.iconSmall),
                  ],
                ),
                Text(_name(q), style: text.h3),
                Text('${groups[q]!.length}', style: text.small),
              ],
            ),
          ),
        ),
      ),
    );

    Widget row(Task t) => Padding(
      padding: EdgeInsets.only(bottom: space.cardGap),
      child: SurfaceCard(
        onTap: () => context.push(AppRoutes.taskDetailPath(t.id)),
        child: Row(
          children: <Widget>[
            TaskCheckbox(
              checked: false,
              label: AppTexts.markDone(t.title),
              onChanged: () => toggleTaskDone(context, ref, t),
            ),
            SizedBox(width: space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(t.title, style: text.h3),
                  TaskMetaChips(
                    task: t,
                    category: categories[t.categoryId],
                    clock: clock,
                    now: now,
                  ),
                ],
              ),
            ),
            const Icon(RbIcons.dragHandle, size: RbSize.iconSmall),
          ],
        ),
      ),
    );

    Widget page(Quadrant q) {
      final List<Task> tasks = groups[q]!;
      return ListView(
        key: Key('quadrant_page_${q.name}'),
        padding: EdgeInsets.fromLTRB(space.sm, 0, space.sm, space.xxxl),
        children: <Widget>[
          if (q == Quadrant.doNow && tasks.length >= 3)
            Padding(
              padding: EdgeInsets.only(bottom: space.md),
              child: SurfaceCard(
                color: colors.softLavender,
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
                    Text(
                      AppTexts.heavyDayBody(2),
                      style: text.small,
                    ),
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
          SizedBox(height: space.md),
          SurfaceCard(
            color: colors.surfaceAlt,
            child: Text(AppTexts.quadrantNote, style: text.small),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text(AppTexts.eisenhowerTitle)),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: space.screenPadding),
              child: Column(
                children: <Widget>[
                  Row(children: <Widget>[mini(Quadrant.doNow), mini(Quadrant.schedule)]),
                  Row(children: <Widget>[mini(Quadrant.quick), mini(Quadrant.reduce)]),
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
