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
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/ui/sleep_reminder_card.dart';
import 'package:relaxplan/features/sleep/data/sleep_conflict_repository.dart';
import 'package:relaxplan/features/sleep/data/sleep_log_values.dart';
import 'package:relaxplan/features/sleep/data/sleep_stats.dart';
import 'package:relaxplan/features/sleep/state/sleep_conflict_providers.dart';
import 'package:relaxplan/features/sleep/state/sleep_log_providers.dart';
import 'package:relaxplan/features/sleep/ui/sleep_log_card.dart';
import 'package:relaxplan/features/stats/state/week_stats.dart';
import 'package:relaxplan/shared/widgets/app_segmented_control.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Rincian Tidur & istirahat (mockup Tidur & istirahat, FR-P033).
///
/// Angka dihitung dari catatan tidur manual (FR-P035, `SleepStats`). Tanpa
/// catatan di periode itu, nilai tampil "–", bukan nol, dan malam yang tidak
/// dicatat tidak ditandai (RULE-P046). "Bentrok jam tidur" memakai riwayat
/// pilihan pada dialog SCR-P32 (TASK-P125, OQ-P117); "–" bila belum ada.
/// Target, jam tidur, dan saklar
/// pengingat berasal dari Pengaturan. Kartu catat tidur ([SleepLogCard])
/// ada di bagian atas (TASK-P124).
class SleepStatsScreen extends ConsumerStatefulWidget {
  const SleepStatsScreen({
    this.initialMonth = false,
    this.initialOffset = 0,
    super.key,
  });

  /// Tab awal: bulan (true) atau minggu (false).
  final bool initialMonth;

  /// 0 = periode berjalan, -1 = sebelumnya, dan seterusnya.
  final int initialOffset;

  @override
  ConsumerState<SleepStatsScreen> createState() => _SleepStatsScreenState();
}

class _SleepStatsScreenState extends ConsumerState<SleepStatsScreen> {
  static const double _barArea = 88;

  /// Ruang di atas batang tertinggi atau garis target.
  static const double _headroom = 1.25;

  late bool _month = widget.initialMonth;
  late int _offset = widget.initialOffset > 0 ? 0 : widget.initialOffset;

  Future<void> _setReminder(bool enabled) async {
    final bool ok = await ref
        .read(settingsActionsProvider)
        .setSleepReminderEnabled(enabled: enabled);
    if (!ok && mounted) {
      Snack.show(context, AppTexts.settingsSaveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final DateTime now = ref.watch(clockProvider)();
    final SettingsRow? settings = ref.watch(settingsProvider).value;
    final int target = settings?.sleepTargetMinutes ?? 480;
    final String bedtime = settings?.bedtime ?? '21:00';
    final bool reminder = settings?.sleepReminderEnabled ?? false;
    final List<SleepLog> logs =
        ref.watch(sleepLogsProvider).value ?? const <SleepLog>[];

    final DateTime thisMonday = WeekStats.mondayOf(now);
    final DateTime monday = DateTime(
      thisMonday.year,
      thisMonday.month,
      thisMonday.day + 7 * _offset,
    );
    final DateTime monthDate = DateTime(now.year, now.month + _offset, 1);
    final List<SleepConflictRecord> conflicts =
        ref.watch(sleepConflictsProvider).value ??
        const <SleepConflictRecord>[];
    final int conflictCount = _month
        ? SleepConflictStats.countMonth(conflicts, monthDate)
        : SleepConflictStats.countWeek(conflicts, monday);
    final SleepSummary summary = _month
        ? SleepStats.summarizeMonth(logs, monthDate)
        : SleepStats.summarizeWeek(logs, monday);

    return Scaffold(
      backgroundColor: colors.pageBg,
      appBar: AppBar(backgroundColor: colors.pageBg),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(space.screenPadding),
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(AppTexts.sleepStatsTitle, style: text.h1),
            ),
            SizedBox(height: space.md),
            const SleepLogCard(),
            SizedBox(height: space.lg),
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
              }),
            ),
            SizedBox(height: space.lg),
            _averageCard(target, summary),
            SizedBox(height: space.lg),
            _chartCard(target, monthDate, monday, logs, summary),
            SizedBox(height: space.lg),
            _habitsCard(summary, conflictCount),
            SizedBox(height: space.lg),
            SurfaceCard(
              key: const Key('sleep_stats_step'),
              color: colors.softPeach,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      ExcludeSemantics(
                        child: Icon(RbIcons.sleep, color: colors.primary),
                      ),
                      SizedBox(width: space.sm),
                      Expanded(
                        child: Text(
                          AppTexts.sleepStatsStepTitle,
                          style: text.h3,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: space.sm),
                  Text(AppTexts.sleepStatsStepBody(bedtime), style: text.small),
                  SizedBox(height: space.md),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      key: const Key('sleep_stats_schedule'),
                      onPressed: () => context.go(AppRoutes.tasks),
                      child: const Text(AppTexts.sleepStatsStepAction),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: space.lg),
            SleepReminderCard(
              title: AppTexts.sleepStatsReminder,
              value: reminder,
              switchKey: const Key('sleep_stats_reminder_switch'),
              caption: AppTexts.sleepStatsReminderCaption,
              onChanged: (bool value) => unawaited(_setReminder(value)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rangeRow(DateTime monday, DateTime monthDate) {
    final text = context.rbText;
    final space = context.rbSpace;
    final String title = _month
        ? AppTexts.statsMonthTitle(monthDate)
        : AppTexts.statsRange(
            monday,
            DateTime(monday.year, monday.month, monday.day + 6),
          );
    return Row(
      children: <Widget>[
        IconButton(
          key: const Key('sleep_stats_previous'),
          tooltip: _month
              ? AppTexts.statsPreviousMonth
              : AppTexts.statsPreviousWeek,
          icon: const Icon(RbIcons.chevronLeft),
          onPressed: () => setState(() => _offset--),
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const ExcludeSemantics(
                child: Icon(RbIcons.calendar, size: RbSize.iconSmall),
              ),
              SizedBox(width: space.sm),
              Flexible(
                child: Text(
                  title,
                  key: const Key('sleep_stats_title'),
                  textAlign: TextAlign.center,
                  style: text.h3,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          key: const Key('sleep_stats_next'),
          tooltip: _month ? AppTexts.statsNextMonth : AppTexts.statsNextWeek,
          icon: const Icon(RbIcons.chevronRight),
          onPressed: _offset < 0 ? () => setState(() => _offset++) : null,
        ),
      ],
    );
  }

  static String _duration(int? minutes) =>
      minutes == null ? '–' : AppTexts.statsDuration(minutes * 60);

  static String _clock(int? minute) => minute == null
      ? '–'
      : AppTexts.clockText(SleepLogValues.clockOfMinute(minute));

  Widget _averageCard(int target, SleepSummary summary) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    return SurfaceCard(
      key: const Key('sleep_stats_average'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _duration(summary.averageMinutes),
            key: const Key('sleep_stats_average_value'),
            style: text.h1,
          ),
          SizedBox(height: space.xs),
          Text(
            AppTexts.sleepStatsAverage(_month),
            style: text.small.copyWith(color: colors.textSecondary),
          ),
          SizedBox(height: space.sm),
          Wrap(
            children: <Widget>[
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: space.md,
                  vertical: space.xs,
                ),
                decoration: BoxDecoration(
                  color: colors.soft,
                  borderRadius: RbRadius.pill,
                ),
                child: Text(
                  AppTexts.sleepStatsTarget(target),
                  key: const Key('sleep_stats_target'),
                  style: text.caption.copyWith(color: colors.primary),
                ),
              ),
            ],
          ),
          SizedBox(height: space.md),
          Text(AppTexts.statsEncourage, style: text.small),
        ],
      ),
    );
  }

  Widget _chartCard(
    int target,
    DateTime monthDate,
    DateTime monday,
    List<SleepLog> logs,
    SleepSummary summary,
  ) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final List<int?> values = _month
        ? SleepStats.weeklyAverages(logs, monthDate)
        : SleepStats.dailyMinutes(logs, monday);
    final int count = values.length;
    final List<String> labels = <String>[
      for (int i = 0; i < count; i++)
        _month ? AppTexts.focusTimeWeekShort(i) : AppTexts.statsDays[i],
    ];
    int highest = target;
    for (final int? value in values) {
      if (value != null) {
        highest = math.max(highest, value);
      }
    }
    final double scale = highest * _headroom;
    final double targetFraction = 1 - target / scale;
    final String semantic = summary.nights == 0
        ? AppTexts.sleepStatsNoData
        : AppTexts.sleepStatsChartSummary(
            summary.nights,
            _duration(summary.averageMinutes),
          );

    return SurfaceCard(
      key: const Key('sleep_stats_chart'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _month ? AppTexts.sleepStatsPerWeek : AppTexts.sleepStatsPerNight,
            style: text.h3,
          ),
          SizedBox(height: space.md),
          // Malam tanpa catatan: kolom kosong bergaris (tanpa tanda).
          Semantics(
            label: semantic,
            excludeSemantics: true,
            child: Column(
              children: <Widget>[
                SizedBox(
                  height: _barArea,
                  child: Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _TargetLinePainter(
                            color: colors.border,
                            fraction: targetFraction,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Text(
                          AppTexts.sleepStatsTarget(target),
                          style: text.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          for (int i = 0; i < count; i++)
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: values[i] == null
                                    ? Container(
                                        width: space.md,
                                        height: space.lg,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: colors.border,
                                          ),
                                          borderRadius: RbRadius.pill,
                                        ),
                                      )
                                    : TweenAnimationBuilder<double>(
                                        key: Key('sleep_stats_bar_$i'),
                                        tween: Tween<double>(
                                          begin: 0,
                                          end: math.max(
                                            values[i]! / scale * _barArea,
                                            space.sm,
                                          ),
                                        ),
                                        duration: RbMotion.resolve(
                                          context,
                                          RbMotion.fill,
                                        ),
                                        curve: RbMotion.appear,
                                        builder:
                                            (
                                              BuildContext context,
                                              double h,
                                              Widget? _,
                                            ) => Container(
                                              width: space.md,
                                              height: h,
                                              decoration: BoxDecoration(
                                                color: colors.primary,
                                                borderRadius: RbRadius.pill,
                                              ),
                                            ),
                                      ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: space.xs),
                Row(
                  children: <Widget>[
                    for (final String label in labels)
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            child: Text(label, style: text.caption),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: space.md),
          if (summary.nights == 0)
            Text(
              AppTexts.sleepStatsNoData,
              key: const Key('sleep_stats_no_data'),
              style: text.caption.copyWith(color: colors.textSecondary),
            ),
        ],
      ),
    );
  }

  Widget _habitsCard(SleepSummary summary, int conflictCount) {
    final text = context.rbText;
    final space = context.rbSpace;
    Widget row(IconData icon, String label, String value) => Padding(
      padding: EdgeInsets.symmetric(vertical: space.xs),
      child: Row(
        children: <Widget>[
          ExcludeSemantics(child: Icon(icon, size: RbSize.iconSmall)),
          SizedBox(width: space.md),
          Expanded(child: Text(label, style: text.small)),
          Text(value, style: text.h3),
        ],
      ),
    );
    return SurfaceCard(
      key: const Key('sleep_stats_habits'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(AppTexts.sleepStatsHabits, style: text.h3),
          SizedBox(height: space.sm),
          row(
            RbIcons.sleep,
            AppTexts.sleepStatsAvgBed,
            _clock(summary.averageBedtimeMinute),
          ),
          row(
            RbIcons.sunrise,
            AppTexts.sleepStatsAvgWake,
            _clock(summary.averageWakeMinute),
          ),
          row(
            RbIcons.clock,
            AppTexts.sleepStatsConflicts,
            conflictCount == 0
                ? '–'
                : AppTexts.sleepStatsConflictCount(conflictCount),
          ),
        ],
      ),
    );
  }
}

/// Garis putus-putus mendatar di [fraction] tinggi dari atas.
class _TargetLinePainter extends CustomPainter {
  const _TargetLinePainter({required this.color, required this.fraction});

  final Color color;
  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    final double y = size.height * fraction;
    for (double x = 0; x < size.width; x += 10) {
      canvas.drawLine(Offset(x, y), Offset(x + 5, y), paint);
    }
  }

  @override
  bool shouldRepaint(_TargetLinePainter old) =>
      old.color != color || old.fraction != fraction;
}
