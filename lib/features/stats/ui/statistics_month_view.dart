import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/stats/state/month_stats.dart';
import 'package:relaxplan/features/stats/ui/stats_tiles.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Isi Statistik tab "Bulan ini" (mockup Statistik, Bulan ini): ringkasan,
/// angka, tugas per minggu, kalender hari selesai, kategori, dan sorotan.
/// Hanya tampilan dari data lokal; rata-rata tidur diberikan pemanggil
/// ([sleepValue], "–" bila belum ada catatan).
class StatisticsMonthView extends StatelessWidget {
  const StatisticsMonthView({
    required this.stats,
    required this.now,
    required this.onSoon,
    this.sleepValue = '–',
    this.onFocus,
    this.onSleep,
    super.key,
  });

  final MonthStats stats;
  final DateTime now;
  final VoidCallback onSoon;

  /// Teks rata-rata tidur bulan yang tampil.
  final String sleepValue;

  /// Membuka rincian Waktu fokus; bawaan "segera hadir" ([onSoon]).
  final VoidCallback? onFocus;

  /// Membuka rincian Tidur & istirahat; bawaan "segera hadir" ([onSoon]).
  final VoidCallback? onSleep;

  bool get _isCurrent =>
      stats.month.year == now.year && stats.month.month == now.month;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _summary(context),
        SizedBox(height: space.lg),
        StatsMetricTile(
          icon: RbIcons.check,
          tint: colors.softMint,
          label: AppTexts.statsDone,
          value: '${stats.done}',
          onTap: onSoon,
        ),
        StatsMetricTile(
          icon: RbIcons.focus,
          tint: colors.softSky,
          label: AppTexts.statsFocus,
          value: AppTexts.statsDuration(stats.focusSeconds),
          onTap: onFocus ?? onSoon,
        ),
        StatsMetricTile(
          icon: RbIcons.sleep,
          tint: colors.softPeach,
          label: AppTexts.statsSleep,
          value: sleepValue,
          onTap: onSleep ?? onSoon,
        ),
        SizedBox(height: space.sm),
        _perWeek(context),
        SizedBox(height: space.lg),
        _calendar(context),
        if (stats.byCategory.isNotEmpty) ...<Widget>[
          SizedBox(height: space.lg),
          StatsCategoryCard(entries: stats.byCategory),
        ],
        if (_hasHighlights) ...<Widget>[
          SizedBox(height: space.xl),
          _highlights(context),
        ],
      ],
    );
  }

  Widget _summary(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String monthName = AppTexts.statsMonthNames[stats.month.month - 1];
    final String previousName =
        AppTexts.statsMonthNames[(stats.month.month + 10) % 12];
    final bool any = stats.done > 0;
    final String body = !any
        ? AppTexts.statsEncourage
        : (_isCurrent
              ? AppTexts.statsMonthPraiseNow(stats.done, now.day)
              : AppTexts.statsMonthPraisePast(stats.done, monthName));
    // Hanya kabar naik; penurunan tidak disorot agar tetap lembut.
    final bool up =
        any && stats.previousDone > 0 && stats.done > stats.previousDone;

    return SurfaceCard(
      key: const Key('stats_month_summary'),
      color: colors.softLavender,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.card,
              shape: BoxShape.circle,
            ),
            child: ExcludeSemantics(
              child: Icon(
                RbIcons.ai,
                size: RbSize.iconSmall,
                color: colors.primary,
              ),
            ),
          ),
          SizedBox(width: space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (any) Text(AppTexts.statsMonthWarm, style: text.h3),
                Text(body, style: text.small),
                if (up) ...<Widget>[
                  SizedBox(height: space.sm),
                  Container(
                    key: const Key('stats_month_up'),
                    padding: EdgeInsets.symmetric(
                      horizontal: space.md,
                      vertical: space.xs,
                    ),
                    decoration: BoxDecoration(
                      color: colors.card,
                      borderRadius: RbRadius.pill,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const ExcludeSemantics(
                          child: Icon(RbIcons.chevronUp, size: RbSize.iconTiny),
                        ),
                        SizedBox(width: space.xs),
                        Flexible(
                          child: Text(
                            AppTexts.statsMonthUp(
                              stats.done - stats.previousDone,
                              previousName,
                            ),
                            style: text.caption,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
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

    return SurfaceCard(
      child: Column(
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
                            color: current ? colors.softLavender : null,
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
                                  child: Container(
                                    width: space.md,
                                    height: future
                                        ? space.lg
                                        : math.max(
                                            w.done == 0 ? 0.0 : 4.0,
                                            88 * w.done / top,
                                          ),
                                    decoration: BoxDecoration(
                                      color: future ? null : colors.primary,
                                      border: future
                                          ? Border.all(color: colors.border)
                                          : null,
                                      borderRadius: RbRadius.pill,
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
      ),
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

    Widget dot() => Container(
      width: 4,
      height: 4,
      decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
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
                color: done ? colors.softLavender : null,
                shape: BoxShape.circle,
                border: today
                    ? Border.all(color: colors.primary, width: 1.5)
                    : null,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.only(bottom: done ? 4 : 0),
                    child: Text(
                      '$day',
                      style: text.small.copyWith(
                        color: future ? colors.textMuted : null,
                      ),
                    ),
                  ),
                  if (done) Positioned(bottom: 3, child: dot()),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SurfaceCard(
      key: const Key('stats_month_calendar'),
      child: Column(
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
                ExcludeSemantics(child: dot()),
                SizedBox(width: space.sm),
                Text(AppTexts.statsMonthLegend, style: text.caption),
              ],
            ),
          ],
        ],
      ),
    );
  }

  bool get _hasHighlights =>
      stats.bestWeekIndex >= 0 || stats.longestFocusSeconds > 0;

  Widget _highlights(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    Widget card(IconData icon, Color tint, String title, String body) {
      return SizedBox(
        width: 220,
        child: SurfaceCard(
          color: tint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.card,
                  shape: BoxShape.circle,
                ),
                child: ExcludeSemantics(
                  child: Icon(
                    icon,
                    size: RbSize.iconSmall,
                    color: colors.primary,
                  ),
                ),
              ),
              SizedBox(height: space.md),
              Text(title, style: text.h3),
              SizedBox(height: space.xs),
              Text(body, style: text.small),
            ],
          ),
        ),
      );
    }

    final int best = stats.bestWeekIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(AppTexts.statsMonthHighlights, style: text.h2),
        ),
        SizedBox(height: space.md),
        SingleChildScrollView(
          key: const Key('stats_month_highlights'),
          scrollDirection: Axis.horizontal,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (best >= 0)
                  card(
                    RbIcons.bestDay,
                    colors.softMint,
                    AppTexts.statsBestWeek(
                      AppTexts.statsWeekLabel(
                        stats.weeks[best].monday,
                        stats.weeks[best].sunday,
                      ),
                    ),
                    AppTexts.statsBestWeekBody(
                      stats.weeks[best].done,
                      stats.weeks[best].focusSeconds,
                    ),
                  ),
                if (best >= 0 && stats.longestFocusSeconds > 0)
                  SizedBox(width: space.md),
                if (stats.longestFocusSeconds > 0)
                  card(
                    RbIcons.focus,
                    colors.softSky,
                    AppTexts.statsLongestFocus,
                    AppTexts.statsLongestFocusBody(
                      stats.longestFocusSeconds ~/ 60,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
