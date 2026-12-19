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
import 'package:relaxplan/features/stats/state/focus_stats.dart';
import 'package:relaxplan/features/stats/state/stats_providers.dart';
import 'package:relaxplan/features/stats/state/week_stats.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/app_segmented_control.dart';
import 'package:relaxplan/shared/widgets/progress_bar.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Rincian Waktu fokus (mockup Waktu fokus, FR-P033): total, fokus per hari
/// (per minggu pada tab bulan), jam paling fokus, dan fokus per tugas, dari
/// data lokal. Tidak membandingkan dengan orang lain atau target.
class FocusTimeScreen extends ConsumerStatefulWidget {
  const FocusTimeScreen({
    this.initialMonth = false,
    this.initialOffset = 0,
    super.key,
  });

  /// Tab awal: bulan (true) atau minggu (false).
  final bool initialMonth;

  /// 0 = periode berjalan, -1 = sebelumnya, dan seterusnya.
  final int initialOffset;

  @override
  ConsumerState<FocusTimeScreen> createState() => _FocusTimeScreenState();
}

class _FocusTimeScreenState extends ConsumerState<FocusTimeScreen> {
  static const int _maxTasks = 5;
  static const double _barArea = 88;

  late bool _month = widget.initialMonth;
  late int _offset = widget.initialOffset > 0 ? 0 : widget.initialOffset;

  /// Jendela jam yang dipilih; null = jendela paling fokus.
  int? _window;

  void _move(int delta) => setState(() {
    _offset += delta;
    _window = null;
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final DateTime now = ref.watch(clockProvider)();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final List<FocusSession> focus =
        ref.watch(statsFocusProvider).value ?? const <FocusSession>[];
    final List<Task> tasks = ref.watch(tasksProvider).value ?? const <Task>[];

    final DateTime thisMonday = WeekStats.mondayOf(now);
    final DateTime monday = DateTime(
      thisMonday.year,
      thisMonday.month,
      thisMonday.day + 7 * _offset,
    );
    final DateTime monthDate = DateTime(now.year, now.month + _offset, 1);
    final FocusStats stats = _month
        ? FocusStats.month(month: monthDate, focus: focus)
        : FocusStats.week(monday: monday, focus: focus);
    // Hari pertama tiap kolom grafik.
    final DateTime anchor = _month ? WeekStats.mondayOf(monthDate) : monday;
    final int step = _month ? 7 : 1;
    final int selectedWindow = _window ?? stats.bestWindow;

    return Scaffold(
      backgroundColor: colors.pageBg,
      appBar: AppBar(backgroundColor: colors.pageBg),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(space.screenPadding),
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(AppTexts.statsFocus, style: text.h1),
            ),
            SizedBox(height: space.md),
            _rangeRow(monday, monthDate),
            SizedBox(height: space.sm),
            AppSegmentedControl<bool>(
              segments: const <AppSegment<bool>>[
                AppSegment<bool>(value: false, label: AppTexts.statsThisWeek),
                AppSegment<bool>(value: true, label: AppTexts.statsThisMonth),
              ],
              selected: _month,
              onChanged: (bool month) => setState(() {
                _month = month;
                _offset = 0;
                _window = null;
              }),
            ),
            SizedBox(height: space.lg),
            _totalCard(stats),
            if (stats.sessionCount > 0) ...<Widget>[
              SizedBox(height: space.lg),
              _chartCard(stats, anchor, step, today),
              if (stats.bestWindow >= 0) ...<Widget>[
                SizedBox(height: space.lg),
                _hoursCard(stats, selectedWindow),
              ],
              ..._taskCards(stats, tasks),
            ],
            SizedBox(height: space.lg),
            SurfaceCard(
              key: const Key('focus_time_thanks'),
              color: colors.softMint,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(AppTexts.focusTimeThanks, style: text.body),
                  SizedBox(height: space.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('focus_time_start'),
                      onPressed: () => unawaited(context.push(AppRoutes.focus)),
                      child: const Text(AppTexts.focusStart),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rangeRow(DateTime monday, DateTime monthDate) {
    final text = context.rbText;
    final space = context.rbSpace;
    return Row(
      children: <Widget>[
        IconButton(
          key: const Key('focus_time_previous'),
          tooltip: _month
              ? AppTexts.statsPreviousMonth
              : AppTexts.statsPreviousWeek,
          icon: const Icon(RbIcons.chevronLeft),
          onPressed: () => _move(-1),
        ),
        Expanded(
          child: _month
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const ExcludeSemantics(
                      child: Icon(RbIcons.calendar, size: RbSize.iconSmall),
                    ),
                    SizedBox(width: space.sm),
                    Flexible(
                      child: Text(
                        AppTexts.statsMonthTitle(monthDate),
                        key: const Key('focus_time_title'),
                        textAlign: TextAlign.center,
                        style: text.h3,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const ExcludeSemantics(
                      child: Icon(RbIcons.calendar, size: RbSize.iconSmall),
                    ),
                    SizedBox(width: space.sm),
                    Flexible(
                      child: Text(
                        AppTexts.statsRange(
                          monday,
                          DateTime(monday.year, monday.month, monday.day + 6),
                        ),
                        key: const Key('focus_time_title'),
                        textAlign: TextAlign.center,
                        style: text.h3,
                      ),
                    ),
                  ],
                ),
        ),
        IconButton(
          key: const Key('focus_time_next'),
          tooltip: _month ? AppTexts.statsNextMonth : AppTexts.statsNextWeek,
          icon: const Icon(RbIcons.chevronRight),
          onPressed: _offset < 0 ? () => _move(1) : null,
        ),
      ],
    );
  }

  Widget _totalCard(FocusStats stats) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    return SurfaceCard(
      key: const Key('focus_time_total'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(AppTexts.statsDuration(stats.totalSeconds), style: text.h1),
          SizedBox(height: space.xs),
          Text(
            AppTexts.focusTimeTotal(_month),
            style: text.small.copyWith(color: colors.textSecondary),
          ),
          SizedBox(height: space.sm),
          Text(
            stats.sessionCount == 0
                ? AppTexts.focusTimeEmpty
                : AppTexts.focusTimeSessions(
                    stats.sessionCount,
                    stats.averageMinutes,
                  ),
            key: const Key('focus_time_sessions'),
            style: text.small,
          ),
        ],
      ),
    );
  }

  Widget _chartCard(
    FocusStats stats,
    DateTime anchor,
    int step,
    DateTime today,
  ) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final int count = stats.perBucket.length;
    final int top = stats.perBucket.fold(1, (a, b) => b > a ? b : a);
    final int best = stats.bestBucket;

    DateTime columnStart(int i) =>
        DateTime(anchor.year, anchor.month, anchor.day + step * i);
    String name(int i) =>
        _month ? AppTexts.focusTimeWeekName(i) : AppTexts.statsDayNames[i];
    String label(int i) =>
        _month ? AppTexts.focusTimeWeekShort(i) : AppTexts.statsDays[i];

    return SurfaceCard(
      key: const Key('focus_time_chart'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _month ? AppTexts.focusTimePerWeek : AppTexts.focusTimePerDay,
            style: text.h3,
          ),
          SizedBox(height: space.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (int i = 0; i < count; i++)
                Expanded(
                  child: _bar(
                    label: label(i),
                    seconds: stats.perBucket[i],
                    fraction: stats.perBucket[i] / top,
                    future: columnStart(i).isAfter(today),
                    current:
                        !columnStart(i).isAfter(today) &&
                        today.isBefore(columnStart(i + 1)),
                  ),
                ),
            ],
          ),
          if (best >= 0) ...<Widget>[
            SizedBox(height: space.md),
            Text(
              AppTexts.focusTimeSummary(stats.totalSeconds, name(best)),
              key: const Key('focus_time_summary'),
              style: text.caption.copyWith(color: colors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  Widget _bar({
    required String label,
    required int seconds,
    required double fraction,
    required bool future,
    required bool current,
  }) {
    final text = context.rbText;
    final space = context.rbSpace;
    final rb = context.rbColors;
    return Semantics(
      label: future ? label : AppTexts.focusTimeBarLabel(label, seconds),
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: space.xs),
        decoration: BoxDecoration(
          color: current ? rb.soft : null,
          borderRadius: RbRadius.card,
        ),
        child: Column(
          children: <Widget>[
            FittedBox(
              child: Text(
                future || seconds == 0 ? '–' : AppTexts.statsDuration(seconds),
                style: text.caption,
              ),
            ),
            SizedBox(height: space.xs),
            SizedBox(
              height: _barArea,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: future || seconds == 0
                    ? Container(
                        width: space.md,
                        height: space.lg,
                        decoration: BoxDecoration(
                          border: Border.all(color: rb.border),
                          borderRadius: RbRadius.pill,
                        ),
                      )
                    // Batang tumbuh dari 0 (350 ms); bila datanya berganti,
                    // tumbuh dari tinggi yang sedang tampil. Pengurangan
                    // gerak: langsung tinggi akhir (RULE-P055).
                    : TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: 0,
                          end: _barArea * fraction,
                        ),
                        duration: RbMotion.resolve(context, RbMotion.fill),
                        curve: RbMotion.appear,
                        builder: (BuildContext context, double h, Widget? _) =>
                            Container(
                              width: space.md,
                              height: h,
                              decoration: BoxDecoration(
                                color: rb.primary,
                                borderRadius: RbRadius.pill,
                              ),
                            ),
                      ),
              ),
            ),
            SizedBox(height: space.xs),
            FittedBox(child: Text(label, style: text.caption)),
          ],
        ),
      ),
    );
  }

  Widget _hoursCard(FocusStats stats, int selected) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String range = AppTexts.focusTimeWindow(focusWindowStarts[selected]);
    return SurfaceCard(
      key: const Key('focus_time_hours'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(AppTexts.focusTimeHours, style: text.h3),
          SizedBox(height: space.md),
          Wrap(
            spacing: space.sm,
            runSpacing: space.sm,
            children: <Widget>[
              for (int i = 0; i < focusWindowStarts.length; i++)
                AppChip(
                  key: Key('focus_time_window_$i'),
                  label: AppTexts.focusTimeWindow(focusWindowStarts[i]),
                  selected: i == selected,
                  onTap: () => setState(() => _window = i),
                ),
            ],
          ),
          SizedBox(height: space.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ExcludeSemantics(
                child: Icon(
                  RbIcons.bestDay,
                  size: RbSize.iconSmall,
                  color: colors.primary,
                ),
              ),
              SizedBox(width: space.sm),
              Expanded(
                child: Text(
                  selected == stats.bestWindow
                      ? AppTexts.focusTimeBestWindow(
                          AppTexts.focusTimeDayParts[selected],
                        )
                      : AppTexts.focusTimeWindowTotal(
                          range,
                          stats.perWindow[selected],
                        ),
                  key: const Key('focus_time_hours_note'),
                  style: text.small,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _taskCards(FocusStats stats, List<Task> tasks) {
    final text = context.rbText;
    final space = context.rbSpace;
    final Map<String, String> titles = <String, String>{
      for (final Task t in tasks)
        if (!t.isDeleted) t.id: t.title,
    };
    final List<MapEntry<String, int>> rows = <MapEntry<String, int>>[
      for (final MapEntry<String, int> e in stats.perTask)
        if (titles.containsKey(e.key)) e,
    ].take(_maxTasks).toList();
    if (rows.isEmpty) {
      return const <Widget>[];
    }
    final int top = rows.first.value;
    return <Widget>[
      SizedBox(height: space.lg),
      Semantics(
        header: true,
        child: Text(AppTexts.focusTimePerTask, style: text.h3),
      ),
      SizedBox(height: space.md),
      for (final MapEntry<String, int> row in rows)
        Padding(
          padding: EdgeInsets.only(bottom: space.sm),
          child: SurfaceCard(
            key: Key('focus_time_task_${row.key}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  titles[row.key]!,
                  style: text.small.copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: space.sm),
                ProgressBar(
                  value: row.value / top,
                  semanticsLabel: AppTexts.focusTimeTaskCaption(
                    titles[row.key]!,
                    row.value,
                  ),
                ),
                SizedBox(height: space.xs),
                ExcludeSemantics(
                  child: Text(
                    AppTexts.focusTimeTaskCaption(titles[row.key]!, row.value),
                    style: text.caption,
                  ),
                ),
              ],
            ),
          ),
        ),
    ];
  }
}
