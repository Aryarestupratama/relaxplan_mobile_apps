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
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/sleep/data/sleep_stats.dart';
import 'package:relaxplan/features/sleep/state/sleep_log_providers.dart';
import 'package:relaxplan/features/stats/state/stats_providers.dart';
import 'package:relaxplan/features/stats/state/week_stats.dart';
import 'package:relaxplan/features/stats/ui/donut_painter.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/count_up.dart';

/// Rekap minggu (SCR-P42, mockup 44, FR-P033): ringkasan minggu berjalan
/// dari data lokal, dengan nada apresiasi dan tanpa perbandingan.
/// Pilihan perasaan hanya ada di layar ini (belum disimpan; OQ-P100).
class RecapScreen extends ConsumerStatefulWidget {
  const RecapScreen({super.key});

  @override
  ConsumerState<RecapScreen> createState() => _RecapScreenState();
}

class _RecapScreenState extends ConsumerState<RecapScreen> {
  int? _mood;

  void _openShare() => unawaited(context.push(AppRoutes.statsShare));

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final DateTime now = ref.watch(clockProvider)();
    final DateTime monday = WeekStats.mondayOf(now);
    final WeekStats stats = WeekStats.from(
      monday: monday,
      tasks: ref.watch(tasksProvider).value ?? const <Task>[],
      focus: ref.watch(statsFocusProvider).value ?? const <FocusSession>[],
    );
    final int? sleepAverage = SleepStats.summarizeWeek(
      ref.watch(sleepLogsProvider).value ?? const <SleepLog>[],
      monday,
    ).averageMinutes;
    final int? sleepTarget = ref
        .watch(settingsProvider)
        .value
        ?.sleepTargetMinutes;
    final List<int> best = stats.bestDays;

    return Scaffold(
      backgroundColor: colors.pageBg,
      appBar: AppBar(
        backgroundColor: colors.pageBg,
        actions: <Widget>[
          IconButton(
            key: const Key('recap_share_top'),
            tooltip: AppTexts.recapShare,
            icon: const Icon(RbIcons.share),
            onPressed: _openShare,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(space.screenPadding),
          children: <Widget>[
            Text(
              AppTexts.statsRange(
                monday,
                DateTime(monday.year, monday.month, monday.day + 6),
              ),
              style: text.small.copyWith(color: colors.textSecondary),
            ),
            SizedBox(height: space.xs),
            Semantics(
              header: true,
              child: Text(
                stats.done > 0 ? AppTexts.statsRecap : AppTexts.recapTitleQuiet,
                style: text.h1,
              ),
            ),
            SizedBox(height: space.sm),
            Text(
              AppTexts.recapSummary(
                stats.done,
                AppTexts.statsDuration(stats.focusSeconds),
                sleepAverage == null
                    ? null
                    : AppTexts.statsDuration(sleepAverage * 60),
              ),
              style: text.small.copyWith(color: colors.textSecondary),
            ),
            SizedBox(height: space.lg),
            _donutCard(stats),
            SizedBox(height: space.lg),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    // Tanpa target waktu fokus (RULE-P046): cincin tanpa persen.
                    child: _ring(
                      icon: RbIcons.focus,
                      value: AppTexts.statsDuration(stats.focusSeconds),
                      caption: AppTexts.recapFocusCaption,
                    ),
                  ),
                  VerticalDivider(width: 1, color: colors.hairline),
                  Expanded(
                    child: _ring(
                      icon: RbIcons.sleep,
                      progress: sleepAverage == null
                          ? null
                          : math.min(1, sleepAverage / (sleepTarget ?? 480)),
                      value: sleepAverage == null
                          ? '–'
                          : AppTexts.statsDuration(sleepAverage * 60),
                      caption: AppTexts.recapSleepCaption,
                      note: AppTexts.recapSleepTarget(
                        AppTexts.recapTarget(sleepTarget ?? 480),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (best.isNotEmpty) ...<Widget>[
              SizedBox(height: space.lg),
              Divider(height: 1, color: colors.hairline),
              Padding(
                key: const Key('recap_best'),
                padding: EdgeInsets.symmetric(vertical: space.md),
                child: Row(
                  children: <Widget>[
                    Icon(
                      RbIcons.bestDay,
                      size: RbSize.iconSmall,
                      color: colors.primary,
                    ),
                    SizedBox(width: space.md),
                    Expanded(
                      child: Text(
                        '${AppTexts.recapBestLabel}: '
                        '${AppTexts.recapBest(<String>[for (final int i in best) AppTexts.statsDayNames[i]])}',
                        style: text.small.copyWith(color: colors.text),
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: colors.hairline),
            ],
            SizedBox(height: space.sectionGap),
            Text(AppTexts.recapMoodTitle, style: text.h3),
            SizedBox(height: space.md),
            Wrap(
              spacing: space.sm,
              runSpacing: space.sm,
              children: <Widget>[
                for (int i = 0; i < 3; i++)
                  AppChip(
                    key: Key('recap_mood_$i'),
                    label: AppTexts.recapMoods[i],
                    icon: <IconData>[
                      RbIcons.moodTired,
                      RbIcons.moodOkay,
                      RbIcons.moodGood,
                    ][i],
                    selected: _mood == i,
                    outlined: true,
                    onTap: () => setState(() => _mood = i),
                  ),
              ],
            ),
            SizedBox(height: space.sm),
            Text(
              AppTexts.recapMoodNote,
              style: text.caption.copyWith(color: colors.textSecondary),
            ),
            SizedBox(height: space.lg),
            Divider(height: 1, color: colors.hairline),
            Padding(
              padding: EdgeInsets.symmetric(vertical: space.sm),
              child: Row(
                children: <Widget>[
                  Icon(
                    RbIcons.ai,
                    size: RbSize.iconSmall,
                    color: colors.primary,
                  ),
                  SizedBox(width: space.md),
                  Expanded(
                    child: Text(
                      AppTexts.recapAiTitle,
                      style: text.small.copyWith(color: colors.text),
                    ),
                  ),
                  TextButton(
                    key: const Key('recap_ai'),
                    onPressed: () => unawaited(context.push(AppRoutes.split)),
                    child: const Text(AppTexts.recapAiAction),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.hairline),
          ],
        ),
      ),
      bottomNavigationBar: Material(
        color: colors.card,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              space.screenPadding,
              space.md,
              space.screenPadding,
              space.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                FilledButton.icon(
                  key: const Key('recap_share'),
                  onPressed: _openShare,
                  icon: const Icon(RbIcons.share),
                  label: const Text(AppTexts.recapShare),
                ),
                SizedBox(height: space.xs),
                TextButton(
                  key: const Key('recap_close'),
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go(AppRoutes.home),
                  child: const Text(AppTexts.recapClose),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Warna isian per urutan: pekat, lavender, lalu putih (makna tetap dari
  /// teks di legenda, RULE-P052).
  List<Color> _fills() {
    final colors = context.rbColors;
    return <Color>[colors.primary, colors.soft, colors.card];
  }

  Widget _donutCard(WeekStats stats) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Map<String, Category> map = ref.watch(categoryMapProvider);
    final List<Color> fills = _fills();
    final List<String> parts = <String>[
      for (final entry in stats.byCategory)
        '${entry.value} ${map[entry.key]?.name ?? AppTexts.statsNoCategory}',
    ];
    final String summary = stats.done > 0
        ? AppTexts.recapDetail(stats.done, parts)
        : AppTexts.recapNone;

    return KeyedSubtree(
      key: const Key('recap_donut'),
      child: Column(
        children: <Widget>[
          Semantics(
            container: true,
            label: summary,
            excludeSemantics: true,
            child: SizedBox(
              width: 176,
              height: 176,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  // Isian menyapu di bawah 400 ms; tanpa gerak bila pengguna
                  // meminta pengurangan gerak (RULE-P055).
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: RbMotion.resolve(context, RbMotion.fill),
                    curve: RbMotion.curve,
                    builder: (_, double t, _) => CustomPaint(
                      size: const Size.square(176),
                      painter: DonutPainter(
                        values: <int>[
                          for (final entry in stats.byCategory) entry.value,
                        ],
                        fills: fills,
                        track: colors.surfaceAlt,
                        outline: colors.primary,
                        progress: t,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // Angka naik dari 0 bersama donat (hanya di Rekap).
                      CountUp(value: stats.done, style: text.h1),
                      Text(AppTexts.recapDoneLabel, style: text.caption),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: space.lg),
          for (int i = 0; i < stats.byCategory.length; i++) ...<Widget>[
            if (i > 0) Divider(height: 1, color: colors.hairline),
            Padding(
              padding: EdgeInsets.symmetric(vertical: space.md),
              child: Row(
                children: <Widget>[
                  Icon(
                    map[stats.byCategory[i].key] == null
                        ? RbIcons.uncategorized
                        : RbIcons.category(
                            map[stats.byCategory[i].key]!.iconKey,
                          ),
                    size: RbSize.iconSmall,
                  ),
                  SizedBox(width: space.sm),
                  Container(
                    width: space.md,
                    height: space.md,
                    decoration: BoxDecoration(
                      color: fills[math.min(i, fills.length - 1)],
                      border: Border.all(color: colors.primary),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  SizedBox(width: space.sm),
                  Expanded(
                    child: Text(
                      map[stats.byCategory[i].key]?.name ??
                          AppTexts.statsNoCategory,
                      style: text.small,
                    ),
                  ),
                  Text('${stats.byCategory[i].value}', style: text.small),
                ],
              ),
            ),
          ],
          SizedBox(height: space.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              summary,
              style: text.caption.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  /// Cincin ringkas. [progress] null = hanya lintasan dengan ikon di tengah
  /// (tanpa angka karangan); selain itu busur dan persennya.
  Widget _ring({
    required IconData icon,
    required String value,
    required String caption,
    double? progress,
    String? note,
  }) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: space.sm),
      child: Column(
        children: <Widget>[
          SizedBox(
            width: RbSize.progressRing,
            height: RbSize.progressRing,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: progress ?? 0,
                    strokeWidth: RbSize.progressRingStroke,
                    color: colors.primary,
                    backgroundColor: colors.soft,
                  ),
                ),
                if (progress == null)
                  Icon(icon, color: colors.primary)
                else
                  // Persen tetap di dalam cincin saat skala teks besar.
                  Padding(
                    padding: EdgeInsets.all(space.md),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${(progress * 100).round()}%',
                        style: text.h3,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: space.md),
          Text(value, style: text.h3),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: text.caption.copyWith(color: colors.textSecondary),
          ),
          if (note != null)
            Text(note, textAlign: TextAlign.center, style: text.caption),
        ],
      ),
    );
  }
}
