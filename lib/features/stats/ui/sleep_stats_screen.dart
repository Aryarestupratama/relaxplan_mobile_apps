import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/stats/ui/stats_cards.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/sleep/data/sleep_conflict_repository.dart';
import 'package:relaxplan/features/sleep/data/sleep_log_values.dart';
import 'package:relaxplan/features/sleep/data/sleep_stats.dart';
import 'package:relaxplan/features/sleep/state/sleep_conflict_providers.dart';
import 'package:relaxplan/features/sleep/state/sleep_log_providers.dart';
import 'package:relaxplan/features/sleep/ui/sleep_log_card.dart';
import 'package:relaxplan/features/stats/state/week_stats.dart';
import 'package:relaxplan/shared/widgets/snack.dart';

/// Rincian Tidur & istirahat (mockup Tidur & istirahat, FR-P033).
///
/// Angka dihitung dari catatan tidur manual (FR-P035, `SleepStats`). Tanpa
/// catatan di periode itu, nilai tampil "–", bukan nol, dan malam yang tidak
/// dicatat tidak ditandai (RULE-P046). "Bentrok jam tidur" memakai riwayat
/// pilihan pada dialog SCR-P32 (TASK-P125, OQ-P117); "–" bila belum ada.
/// Target dan saklar pengingat berasal dari Pengaturan. Kartu catat tidur
/// ([SleepLogCard]) ada di bagian atas (TASK-P124). Periode (minggu atau
/// bulan) dipilih di layar Statistik; layar ini tidak punya pemilih sendiri.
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
  static const double _barArea = 112;

  /// Tinggi batang tertinggi; sisanya ruang untuk angka di atasnya.
  static const double _barMax = 80;
  static const double _labelHeight = 20;

  bool get _month => widget.initialMonth;
  int get _offset => widget.initialOffset > 0 ? 0 : widget.initialOffset;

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
    final SleepSummary summary = _month
        ? SleepStats.summarizeMonth(logs, monthDate)
        : SleepStats.summarizeWeek(logs, monday);

    return Scaffold(
      backgroundColor: colors.surfaceAlt,
      appBar: AppBar(backgroundColor: colors.surfaceAlt),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(space.screenPadding),
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(AppTexts.sleepStatsTitle, style: text.h1),
            ),
            SizedBox(height: space.md),
            const StatsPanel(child: SleepLogCard()),
            SizedBox(height: space.md),
            StatsPanel(child: _average(target, summary, monday, monthDate)),
            SizedBox(height: space.md),
            StatsPanel(
              child: _chart(target, monthDate, monday, now, logs, summary),
            ),
            SizedBox(height: space.md),
            StatsPanel(child: _habits(summary, conflicts)),
            SizedBox(height: space.md),
            StatsPanel(
              padding: EdgeInsets.symmetric(horizontal: space.md),
              child: _reminderRow(reminder),
            ),
          ],
        ),
      ),
    );
  }

  static String _duration(int? minutes) =>
      minutes == null ? '–' : AppTexts.statsDuration(minutes * 60);

  static String _clock(int? minute) => minute == null
      ? '–'
      : AppTexts.clockText(SleepLogValues.clockOfMinute(minute));

  Widget _average(
    int target,
    SleepSummary summary,
    DateTime monday,
    DateTime monthDate,
  ) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    // Periode yang sudah lewat disebut dengan tanggalnya, bukan "ini".
    final String caption = _offset == 0
        ? AppTexts.sleepStatsAverage(_month)
        : AppTexts.sleepStatsAveragePast(
            _month
                ? AppTexts.statsMonthTitle(monthDate)
                : AppTexts.statsRange(
                    monday,
                    DateTime(monday.year, monday.month, monday.day + 6),
                  ),
          );
    return Row(
      key: const Key('sleep_stats_average'),
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                _duration(summary.averageMinutes),
                key: const Key('sleep_stats_average_value'),
                style: text.h1,
              ),
              Text(caption, style: text.small),
            ],
          ),
        ),
        SizedBox(width: space.sm),
        Flexible(
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: space.md,
              vertical: space.xs,
            ),
            decoration: BoxDecoration(
              color: colors.soft,
              borderRadius: RbRadius.pill,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ExcludeSemantics(
                  child: Icon(
                    RbIcons.sleep,
                    size: RbSize.iconTiny,
                    color: colors.primary,
                  ),
                ),
                SizedBox(width: space.xs),
                Flexible(
                  child: Text(
                    AppTexts.sleepStatsTarget(target),
                    key: const Key('sleep_stats_target'),
                    style: text.caption.copyWith(color: colors.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _chart(
    int target,
    DateTime monthDate,
    DateTime monday,
    DateTime now,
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
    int highest = target;
    for (final int? value in values) {
      if (value != null) {
        highest = math.max(highest, value);
      }
    }
    final double targetY = _barArea - target / highest * _barMax;
    // Hari ini disorot hanya pada minggu berjalan.
    final int today = !_month && _offset == 0 ? now.weekday - 1 : -1;
    final String semantic = summary.nights == 0
        ? AppTexts.sleepStatsNoData
        : AppTexts.sleepStatsChartSummary(
            summary.nights,
            _duration(summary.averageMinutes),
          );
    // Satu malam tercatat: sebut harinya.
    final int only = !_month && summary.nights == 1
        ? values.indexWhere((int? v) => v != null)
        : -1;

    Widget column(int i) {
      final int? value = values[i];
      return Container(
        decoration: BoxDecoration(
          color: i == today ? colors.soft : null,
          borderRadius: RbRadius.card,
        ),
        child: Column(
          children: <Widget>[
            SizedBox(
              height: _barArea,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  SizedBox(
                    height: _labelHeight,
                    child: FittedBox(
                      child: Text(
                        value == null
                            ? '–'
                            : AppTexts.focusTimeBarValue(value * 60),
                        style: text.caption,
                      ),
                    ),
                  ),
                  if (value == null)
                    Container(
                      width: space.md,
                      height: space.lg,
                      decoration: BoxDecoration(
                        color: colors.surfaceAlt,
                        borderRadius: RbRadius.input,
                      ),
                    )
                  else
                    TweenAnimationBuilder<double>(
                      key: Key('sleep_stats_bar_$i'),
                      tween: Tween<double>(
                        begin: 0,
                        end: math.max(value / highest * _barMax, space.sm),
                      ),
                      duration: RbMotion.resolve(context, RbMotion.fill),
                      curve: RbMotion.appear,
                      builder: (BuildContext context, double h, Widget? _) =>
                          Container(
                            width: space.md,
                            height: h,
                            decoration: BoxDecoration(
                              color: colors.primary,
                              borderRadius: RbRadius.input,
                            ),
                          ),
                    ),
                ],
              ),
            ),
            SizedBox(height: space.xs),
            SizedBox(
              height: _labelHeight,
              child: FittedBox(
                child: Text(
                  _month
                      ? AppTexts.focusTimeWeekShort(i)
                      : AppTexts.statsDays[i],
                  style: text.caption,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      key: const Key('sleep_stats_chart'),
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
          child: Stack(
            children: <Widget>[
              Row(
                children: <Widget>[
                  for (int i = 0; i < count; i++) Expanded(child: column(i)),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: _barArea,
                child: CustomPaint(
                  painter: _TargetLinePainter(
                    color: colors.textMuted,
                    fraction: targetY / _barArea,
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: targetY - _labelHeight,
                height: _labelHeight,
                child: FittedBox(
                  child: Text(
                    AppTexts.sleepStatsTarget(target),
                    style: text.caption,
                  ),
                ),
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
          )
        else
          Text(
            only >= 0
                ? AppTexts.sleepStatsOneNight(
                    _duration(values[only]),
                    AppTexts.statsDayNames[only],
                  )
                : semantic,
            style: text.caption.copyWith(color: colors.textSecondary),
          ),
      ],
    );
  }

  Widget _habits(SleepSummary summary, List<SleepConflictRecord> conflicts) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final DateTime now = ref.watch(clockProvider)();
    final DateTime thisMonday = WeekStats.mondayOf(now);
    final DateTime monday = DateTime(
      thisMonday.year,
      thisMonday.month,
      thisMonday.day + 7 * _offset,
    );
    final DateTime monthDate = DateTime(now.year, now.month + _offset, 1);
    int countOf(Iterable<SleepConflictRecord> records) => _month
        ? SleepConflictStats.countMonth(records, monthDate)
        : SleepConflictStats.countWeek(records, monday);
    final int total = countOf(conflicts);
    // "sudah diatur ulang" hanya bila semua bentrok memang digeser.
    final bool allShifted =
        total > 0 &&
        countOf(conflicts.where((r) => r.action == 'shifted')) == total;

    Widget row(IconData icon, String label, {String? value, String? caption}) =>
        Padding(
          padding: EdgeInsets.symmetric(vertical: space.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ExcludeSemantics(child: Icon(icon, size: RbSize.iconSmall)),
              SizedBox(width: space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(label, style: text.small.copyWith(color: colors.text)),
                    if (caption != null) Text(caption, style: text.caption),
                  ],
                ),
              ),
              if (value != null) Text(value, style: text.h3),
            ],
          ),
        );

    return Column(
      key: const Key('sleep_stats_habits'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(AppTexts.sleepStatsHabits, style: text.h3),
        SizedBox(height: space.sm),
        row(
          RbIcons.sleep,
          AppTexts.sleepStatsAvgBed,
          value: _clock(summary.averageBedtimeMinute),
        ),
        Divider(height: 1, color: colors.border),
        row(
          RbIcons.periodNoon,
          AppTexts.sleepStatsAvgWake,
          value: _clock(summary.averageWakeMinute),
        ),
        Divider(height: 1, color: colors.border),
        row(
          RbIcons.clock,
          AppTexts.sleepStatsConflicts,
          caption: total == 0
              ? '–'
              : AppTexts.sleepStatsConflictCaption(
                  total,
                  rescheduled: allShifted,
                ),
        ),
      ],
    );
  }

  Widget _reminderRow(bool value) {
    final text = context.rbText;
    final space = context.rbSpace;
    void change(bool enabled) => unawaited(_setReminder(enabled));

    return MergeSemantics(
      child: InkWell(
        onTap: () => change(!value),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: space.md),
          child: Row(
            children: <Widget>[
              const ExcludeSemantics(
                child: Icon(RbIcons.sleep, size: RbSize.iconSmall),
              ),
              SizedBox(width: space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(AppTexts.sleepStatsReminder, style: text.body),
                    Text(
                      AppTexts.sleepStatsReminderCaption,
                      style: text.caption,
                    ),
                  ],
                ),
              ),
              SizedBox(width: space.sm),
              Switch(
                key: const Key('sleep_stats_reminder_switch'),
                value: value,
                onChanged: change,
              ),
            ],
          ),
        ),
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
