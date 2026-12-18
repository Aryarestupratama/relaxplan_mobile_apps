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
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/settings/ui/sleep_reminder_card.dart';
import 'package:relaxplan/features/stats/state/week_stats.dart';
import 'package:relaxplan/shared/widgets/app_segmented_control.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Rincian Tidur & istirahat (mockup Tidur & istirahat, FR-P033).
///
/// Hanya tampilan: aplikasi belum mencatat tidur, jadi rata-rata, grafik,
/// dan kebiasaan tampil kosong ("–") dan tidak memakai angka contoh
/// (OQ-P99a, OQ-P115). Yang nyata: target, jam tidur, dan saklar pengingat
/// dari Pengaturan.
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

  /// Garis target digambar di 20% dari atas area batang; tanpa skala karena
  /// belum ada data (OQ-P115).
  static const double _targetFraction = 0.2;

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

    final DateTime thisMonday = WeekStats.mondayOf(now);
    final DateTime monday = DateTime(
      thisMonday.year,
      thisMonday.month,
      thisMonday.day + 7 * _offset,
    );
    final DateTime monthDate = DateTime(now.year, now.month + _offset, 1);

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
            _averageCard(target),
            SizedBox(height: space.lg),
            _chartCard(target, monthDate),
            SizedBox(height: space.lg),
            _habitsCard(),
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
                  Text(
                    AppTexts.sleepStatsStepBody(bedtime),
                    style: text.small,
                  ),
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

  Widget _averageCard(int target) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    return SurfaceCard(
      key: const Key('sleep_stats_average'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Belum ada data tidur; jangan tampilkan angka palsu (OQ-P99a).
          Text('–', style: text.h1),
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
                  color: colors.softLavender,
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

  Widget _chartCard(int target, DateTime monthDate) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final DateTime first = DateTime(monthDate.year, monthDate.month, 1);
    final DateTime last = DateTime(monthDate.year, monthDate.month + 1, 0);
    final int weeks =
        DateTime.utc(last.year, last.month, last.day)
            .difference(
              DateTime.utc(
                WeekStats.mondayOf(first).year,
                WeekStats.mondayOf(first).month,
                WeekStats.mondayOf(first).day,
              ),
            )
            .inDays ~/
            7 +
        1;
    final int count = _month ? weeks : 7;
    final List<String> labels = <String>[
      for (int i = 0; i < count; i++)
        _month ? AppTexts.focusTimeWeekShort(i) : AppTexts.statsDays[i],
    ];

    return SurfaceCard(
      key: const Key('sleep_stats_chart'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _month
                ? AppTexts.sleepStatsPerWeek
                : AppTexts.sleepStatsPerNight,
            style: text.h3,
          ),
          SizedBox(height: space.md),
          // Belum ada data tidur: kolom kosong bergaris dan garis target.
          Semantics(
            label: AppTexts.sleepStatsNoData,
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
                            fraction: _targetFraction,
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
                                child: Container(
                                  width: space.md,
                                  height: space.lg,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: colors.border),
                                    borderRadius: RbRadius.pill,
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
          Text(
            AppTexts.sleepStatsNoData,
            key: const Key('sleep_stats_no_data'),
            style: text.caption.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _habitsCard() {
    final text = context.rbText;
    final space = context.rbSpace;
    Widget row(IconData icon, String label) => Padding(
      padding: EdgeInsets.symmetric(vertical: space.xs),
      child: Row(
        children: <Widget>[
          ExcludeSemantics(child: Icon(icon, size: RbSize.iconSmall)),
          SizedBox(width: space.md),
          Expanded(child: Text(label, style: text.small)),
          // Belum ada data tidur (OQ-P99a).
          Text('–', style: text.h3),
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
          row(RbIcons.sleep, AppTexts.sleepStatsAvgBed),
          row(RbIcons.sunrise, AppTexts.sleepStatsAvgWake),
          row(RbIcons.clock, AppTexts.sleepStatsConflicts),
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
