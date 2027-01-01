import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:relaxplan/shared/widgets/grow_bar.dart';
import 'package:relaxplan/features/stats/ui/stats_cards.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/stats/state/month_stats.dart';
import 'package:relaxplan/features/stats/ui/stats_tiles.dart';

/// Isi Statistik tab "Bulan ini" (mockup Statistik, Bulan ini): ringkasan,
/// angka, tugas per minggu, kalender hari selesai, dan kategori.
/// Hanya tampilan dari data lokal; rata-rata tidur diberikan pemanggil
/// ([sleepValue], "–" bila belum ada catatan).
class StatisticsMonthView extends StatelessWidget {
  const StatisticsMonthView({
    required this.stats,
    required this.now,
    this.sleepValue = '–',
    this.onFocus,
    this.onSleep,
    super.key,
  });

  final MonthStats stats;
  final DateTime now;

  /// Teks rata-rata tidur bulan yang tampil.
  final String sleepValue;

  /// Membuka rincian Waktu fokus; null berarti tidak bisa diketuk.
  final VoidCallback? onFocus;

  /// Membuka rincian Tidur & istirahat; null berarti tidak bisa diketuk.
  final VoidCallback? onSleep;

  bool get _isCurrent =>
      stats.month.year == now.year && stats.month.month == now.month;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _summary(context),
        SizedBox(height: space.lg),
        StatsMetricRow(
          items: <StatsMetric>[
            (
              key: const Key('stats_month_metric_done'),
              icon: RbIcons.check,
              label: AppTexts.statsDone,
              value: '${stats.done}',
              onTap: null,
            ),
            (
              key: const Key('stats_month_metric_focus'),
              icon: RbIcons.focus,
              label: AppTexts.statsFocus,
              value: AppTexts.statsDuration(stats.focusSeconds),
              onTap: onFocus,
            ),
            (
              key: const Key('stats_month_metric_sleep'),
              icon: RbIcons.sleep,
              label: AppTexts.statsSleep,
              value: sleepValue,
              onTap: onSleep,
            ),
          ],
        ),
        SizedBox(height: space.md),
        StatsPanel(child: _perWeek(context)),
        SizedBox(height: space.md),
        StatsPanel(child: _calendar(context)),
        if (stats.byCategory.isNotEmpty) ...<Widget>[
          SizedBox(height: space.md),
          StatsPanel(child: StatsCategoryCard(entries: stats.byCategory)),
        ],
      ],
    );
  }

  Widget _summary(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String previousName =
        AppTexts.statsMonthNames[(stats.month.month + 10) % 12];
    // Hanya kabar naik; penurunan tidak disorot agar tetap lembut.
    final bool up = stats.previousDone > 0 && stats.done > stats.previousDone;

    return Column(
      key: const Key('stats_month_summary'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(AppTexts.statsDoneHeadline(stats.done), style: text.h2),
        if (up) ...<Widget>[
          SizedBox(height: space.xs),
          Row(
            key: const Key('stats_month_up'),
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
                  AppTexts.statsMonthUp(
                    stats.done - stats.previousDone,
                    previousName,
                  ),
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
      ],
    );
  }

  Widget _perWeek(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final DateTime today = DateTime(now.year, now.month, now.day);
    final int top = math.max(
      1,
      stats.weeks.map((w) => w.done).reduce(math.max),
    );
    final int best = stats.bestWeekIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(AppTexts.statsMonthPerWeek, style: text.h3),
        ),
        SizedBox(height: space.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            for (final MonthWeek w in stats.weeks)
              Expanded(
                child: Builder(
                  builder: (BuildContext context) {
                    final bool future = w.monday.isAfter(today);
                    final bool current = !future && !w.sunday.isBefore(today);
                    final String label = AppTexts.statsWeekLabel(
                      w.monday,
                      w.sunday,
                    );
                    return Semantics(
                      label: future
                          ? label
                          : '$label: ${AppTexts.statsTaskCount(w.done)}',
                      excludeSemantics: true,
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: space.xs),
                        decoration: BoxDecoration(
                          color: current ? colors.soft : null,
                          borderRadius: RbRadius.card,
                        ),
                        child: Column(
                          children: <Widget>[
                            Text(
                              future ? '–' : '${w.done}',
                              style: text.caption,
                            ),
                            SizedBox(height: space.xs),
                            SizedBox(
                              height: 88,
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: GrowBar(
                                  child: Container(
                                    width: space.md,
                                    height: future
                                        ? space.lg
                                        : math.max(
                                            w.done == 0 ? 0.0 : 4.0,
                                            88 * w.done / top,
                                          ),
                                    decoration: BoxDecoration(
                                      color: future
                                          ? colors.surfaceAlt
                                          : colors.primary,
                                      borderRadius: RbRadius.input,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: space.xs),
                            Text(
                              label,
                              style: text.caption,
                              textAlign: TextAlign.center,
                              maxLines: 3,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
        if (stats.done > 0 && best >= 0) ...<Widget>[
          SizedBox(height: space.md),
          Text(
            AppTexts.statsMonthSummary(
              stats.done,
              AppTexts.statsWeekLabel(
                stats.weeks[best].monday,
                stats.weeks[best].sunday,
              ),
            ),
            style: text.caption.copyWith(color: colors.textSecondary),
          ),
        ],
      ],
    );
  }

  Widget _calendar(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final int lead =
        DateTime(stats.month.year, stats.month.month, 1).weekday - 1;
    final int total = stats.daysInMonth;
    final int rows = ((lead + total) / 7).ceil();
    final String monthName = AppTexts.statsMonthNames[stats.month.month - 1];
    final int marked = stats.doneDays
        .where((d) => d <= stats.elapsedDays)
        .length;

    Widget badge() => Container(
      width: space.lg,
      height: space.lg,
      decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
      child: Icon(RbIcons.check, size: space.md, color: colors.onPrimary),
    );

    Widget cell(int day) {
      final bool done = stats.doneDays.contains(day);
      final bool today = _isCurrent && day == now.day;
      final bool future = day > stats.elapsedDays;
      return Semantics(
        label: AppTexts.statsMonthDayLabel(day, monthName, done),
        excludeSemantics: true,
        child: SizedBox(
          height: 40,
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: done ? colors.soft : null,
                shape: BoxShape.circle,
                border: today
                    ? Border.all(color: colors.primary, width: 1.5)
                    : null,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: <Widget>[
                  Text(
                    '$day',
                    style: text.small.copyWith(
                      color: future ? colors.textMuted : null,
                    ),
                  ),
                  if (done) Positioned(right: -2, bottom: -2, child: badge()),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      key: const Key('stats_month_calendar'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(AppTexts.statsMonthDays, style: text.h3),
        ),
        SizedBox(height: space.md),
        Row(
          children: <Widget>[
            for (final String d in AppTexts.statsDays)
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    d,
                    style: text.caption,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: space.xs),
        for (int r = 0; r < rows; r++)
          Row(
            children: <Widget>[
              for (int c = 0; c < 7; c++)
                Expanded(
                  child: Builder(
                    builder: (BuildContext context) {
                      final int day = r * 7 + c - lead + 1;
                      if (day < 1 || day > total) {
                        return const SizedBox(height: 40);
                      }
                      return cell(day);
                    },
                  ),
                ),
            ],
          ),
        if (stats.elapsedDays > 0) ...<Widget>[
          SizedBox(height: space.md),
          Text(
            AppTexts.statsMonthDaysCount(marked, stats.elapsedDays),
            key: const Key('stats_month_days_count'),
            style: text.small,
          ),
          SizedBox(height: space.xs),
          Row(
            children: <Widget>[
              ExcludeSemantics(child: badge()),
              SizedBox(width: space.sm),
              Text(AppTexts.statsMonthLegend, style: text.caption),
            ],
          ),
        ],
      ],
    );
  }
}
