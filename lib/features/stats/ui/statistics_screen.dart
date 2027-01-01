import 'package:relaxplan/features/stats/ui/stats_cards.dart';

import 'dart:async';
import 'dart:math' as math;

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
import 'package:relaxplan/features/stats/state/month_stats.dart';
import 'package:relaxplan/features/stats/state/stats_providers.dart';
import 'package:relaxplan/features/stats/state/week_stats.dart';
import 'package:relaxplan/features/stats/ui/statistics_month_view.dart';
import 'package:relaxplan/features/stats/ui/stats_tiles.dart';
import 'package:relaxplan/features/sleep/data/sleep_stats.dart';
import 'package:relaxplan/features/sleep/state/sleep_log_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/staggered.dart';

/// Statistik: ringkasan (SCR-P39, mockup 43, FR-P033).
class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  /// 0 = minggu berjalan, -1 = minggu lalu, dan seterusnya.
  int _offset = 0;

  /// Tab Bulan ini; 0 = bulan berjalan, -1 = bulan lalu, dan seterusnya.
  bool _month = false;
  int _monthOffset = 0;

  /// Rata-rata tidur, atau "–" bila periode itu belum ada catatan.
  static String _sleepValue(int? minutes) =>
      minutes == null ? '–' : AppTexts.statsDuration(minutes * 60);

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final DateTime now = ref.watch(clockProvider)();
    final DateTime current = WeekStats.mondayOf(now);
    final DateTime monday = DateTime(
      current.year,
      current.month,
      current.day + 7 * _offset,
    );
    final WeekStats stats = WeekStats.from(
      monday: monday,
      tasks: ref.watch(tasksProvider).value ?? const <Task>[],
      focus: ref.watch(statsFocusProvider).value ?? const <FocusSession>[],
    );
    final DateTime monthDate = DateTime(now.year, now.month + _monthOffset, 1);
    final List<SleepLog> sleepLogs =
        ref.watch(sleepLogsProvider).value ?? const <SleepLog>[];
    final int? weekSleep = SleepStats.summarizeWeek(
      sleepLogs,
      monday,
    ).averageMinutes;
    final int? monthSleep = SleepStats.summarizeMonth(
      sleepLogs,
      monthDate,
    ).averageMinutes;
    // Selisih dengan minggu sebelum minggu yang tampil.
    final int up =
        stats.done -
        WeekStats.from(
          monday: DateTime(monday.year, monday.month, monday.day - 7),
          tasks: ref.watch(tasksProvider).value ?? const <Task>[],
          focus: const <FocusSession>[],
        ).done;
    // Indeks hari ini di minggu yang tampil; 7 bila minggu sudah lewat.
    final int today = _offset == 0 ? now.weekday - 1 : 7;

    return Scaffold(
      backgroundColor: colors.surfaceAlt,
      appBar: AppBar(backgroundColor: colors.surfaceAlt),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(space.screenPadding),
          children: <Widget>[
            Staggered(
              duration: RbMotion.appearLong,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(AppTexts.statsTitle, style: text.h1),
                ),
                SizedBox(height: space.md),
                StatsPanel(
                  padding: EdgeInsets.zero,
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        key: const Key('stats_previous'),
                        tooltip: _month
                            ? AppTexts.statsPreviousMonth
                            : AppTexts.statsPreviousWeek,
                        icon: const Icon(RbIcons.chevronLeft),
                        onPressed: () => setState(() {
                          if (_month) {
                            _monthOffset--;
                          } else {
                            _offset--;
                          }
                        }),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            const ExcludeSemantics(
                              child: Icon(
                                RbIcons.calendar,
                                size: RbSize.iconSmall,
                              ),
                            ),
                            SizedBox(width: space.sm),
                            Flexible(
                              child: Text(
                                _month
                                    ? AppTexts.statsMonthTitle(monthDate)
                                    : AppTexts.statsRange(
                                        monday,
                                        DateTime(
                                          monday.year,
                                          monday.month,
                                          monday.day + 6,
                                        ),
                                      ),
                                key: _month
                                    ? const Key('stats_month_title')
                                    : null,
                                textAlign: TextAlign.center,
                                style: text.h3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const Key('stats_next'),
                        tooltip: _month
                            ? AppTexts.statsNextMonth
                            : AppTexts.statsNextWeek,
                        icon: const Icon(RbIcons.chevronRight),
                        onPressed: (_month ? _monthOffset : _offset) < 0
                            ? () => setState(() {
                                if (_month) {
                                  _monthOffset++;
                                } else {
                                  _offset++;
                                }
                              })
                            : null,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: space.sm),
                Container(
                  padding: EdgeInsets.all(space.xs),
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: RbRadius.pill,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _segment(
                          const Key('stats_week'),
                          AppTexts.statsWeekly,
                          selected: !_month,
                          onTap: () => setState(() {
                            _month = false;
                            _offset = 0;
                          }),
                        ),
                      ),
                      Expanded(
                        child: _segment(
                          const Key('stats_month'),
                          AppTexts.statsMonthly,
                          selected: _month,
                          onTap: () => setState(() {
                            _month = true;
                            _monthOffset = 0;
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: space.lg),
                if (_month)
                  StatisticsMonthView(
                    stats: MonthStats.from(
                      month: monthDate,
                      now: now,
                      tasks: ref.watch(tasksProvider).value ?? const <Task>[],
                      focus:
                          ref.watch(statsFocusProvider).value ??
                          const <FocusSession>[],
                    ),
                    now: now,
                    sleepValue: _sleepValue(monthSleep),
                    onSleep: () => unawaited(
                      context.push(
                        AppRoutes.statsSleepPath(
                          month: true,
                          offset: _monthOffset,
                        ),
                      ),
                    ),
                    onFocus: () => unawaited(
                      context.push(
                        AppRoutes.statsFocusPath(
                          month: true,
                          offset: _monthOffset,
                        ),
                      ),
                    ),
                  )
                else ...<Widget>[
                  Text(AppTexts.statsDoneHeadline(stats.done), style: text.h2),
                  if (up > 0) ...<Widget>[
                    SizedBox(height: space.xs),
                    Row(
                      key: const Key('stats_week_up'),
                      children: <Widget>[
                        ExcludeSemantics(
                          child: Icon(
                            RbIcons.arrowUp,
                            size: RbSize.iconStatus,
                            color: colors.textSecondary,
                          ),
                        ),
                        SizedBox(width: space.xs),
                        Expanded(
                          child: Text(
                            _offset == 0
                                ? AppTexts.statsWeekUp(up)
                                : AppTexts.statsWeekUpPast(up),
                            style: text.small,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (stats.done == 0) ...<Widget>[
                    SizedBox(height: space.xs),
                    Text(AppTexts.statsEncourage, style: text.small),
                  ],
                  SizedBox(height: space.lg),
                  StatsMetricRow(
                    items: <StatsMetric>[
                      (
                        key: const Key('stats_metric_done'),
                        icon: RbIcons.check,
                        label: AppTexts.statsDoneShort,
                        value: '${stats.done}',
                        onTap: null,
                      ),
                      (
                        key: const Key('stats_metric_focus'),
                        icon: RbIcons.focus,
                        label: AppTexts.statsFocusShort,
                        value: AppTexts.statsDuration(stats.focusSeconds),
                        onTap: () => unawaited(
                          context.push(
                            AppRoutes.statsFocusPath(offset: _offset),
                          ),
                        ),
                      ),
                      (
                        key: const Key('stats_metric_sleep'),
                        icon: RbIcons.sleep,
                        label: AppTexts.statsSleepShort,
                        value: _sleepValue(weekSleep),
                        onTap: () => unawaited(
                          context.push(
                            AppRoutes.statsSleepPath(offset: _offset),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: space.md),
                  StatsPanel(child: _chart(stats, today)),
                  if (stats.byCategory.isNotEmpty) ...<Widget>[
                    SizedBox(height: space.md),
                    StatsPanel(
                      child: StatsCategoryCard(entries: stats.byCategory),
                    ),
                  ],
                  SizedBox(height: space.lg),
                  StatsPanel(
                    padding: EdgeInsets.zero,
                    child: InkWell(
                      key: const Key('stats_recap'),
                      onTap: () =>
                          unawaited(context.push(AppRoutes.statsRecap)),
                      child: Padding(
                        padding: EdgeInsets.all(space.md),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: RbSize.settingsIconBox,
                              height: RbSize.settingsIconBox,
                              decoration: BoxDecoration(
                                color: colors.soft,
                                borderRadius: RbRadius.input,
                              ),
                              child: const Icon(
                                RbIcons.focus,
                                size: RbSize.iconSmall,
                              ),
                            ),
                            SizedBox(width: space.md),
                            Expanded(
                              child: Text(
                                AppTexts.statsRecap,
                                style: text.body,
                              ),
                            ),
                            const Icon(
                              RbIcons.chevronRight,
                              size: RbSize.iconSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _segment(
    Key key,
    String label, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    return selected
        ? FilledButton(key: key, onPressed: onTap, child: Text(label))
        : TextButton(key: key, onPressed: onTap, child: Text(label));
  }

  Widget _chart(WeekStats stats, int today) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final int top = math.max(1, stats.perDay.reduce(math.max));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(AppTexts.statsPerDay, style: text.h3),
        SizedBox(height: space.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            for (int i = 0; i < 7; i++)
              Expanded(
                child: Semantics(
                  label: i > today
                      ? AppTexts.statsDays[i]
                      : '${AppTexts.statsDays[i]}: '
                            '${AppTexts.statsTaskCount(stats.perDay[i])}',
                  excludeSemantics: true,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: space.xs),
                    decoration: BoxDecoration(
                      color: i == today ? colors.soft : null,
                      borderRadius: RbRadius.card,
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          i > today ? '–' : '${stats.perDay[i]}',
                          style: text.caption,
                        ),
                        SizedBox(height: space.xs),
                        SizedBox(
                          height: 88,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: space.md,
                              height: i > today
                                  ? space.lg
                                  : 88 * stats.perDay[i] / top,
                              decoration: BoxDecoration(
                                color: i > today
                                    ? colors.surfaceAlt
                                    : colors.primary,
                                borderRadius: RbRadius.input,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: space.xs),
                        FittedBox(
                          child: Text(
                            AppTexts.statsDays[i],
                            style: text.caption,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (stats.done > 0) ...<Widget>[
          SizedBox(height: space.md),
          Text(
            AppTexts.statsSummary(stats.done, <String>[
              for (int i = 0; i < 7; i++)
                if (stats.perDay[i] == stats.perDay.reduce(math.max))
                  AppTexts.statsDayNames[i],
            ]),
            style: text.caption.copyWith(color: colors.textSecondary),
          ),
        ],
      ],
    );
  }
}
