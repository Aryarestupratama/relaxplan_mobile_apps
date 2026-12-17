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
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/stats/state/stats_providers.dart';
import 'package:relaxplan/features/stats/state/week_stats.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';
import 'package:relaxplan/shared/widgets/snack.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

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

  // Bagikan memakai `share_plus` yang dilarang (RULE-P031).
  void _soon() => Snack.show(context, AppTexts.settingsSoon);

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
    final int? sleepTarget = ref.watch(settingsProvider).value?.sleepTargetMinutes;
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
            onPressed: _soon,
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
                stats.done > 0 ? AppTexts.recapTitle : AppTexts.recapTitleQuiet,
                style: text.h1,
              ),
            ),
            SizedBox(height: space.sm),
            Text(
              AppTexts.recapSubtitle,
              style: text.small.copyWith(color: colors.textSecondary),
            ),
            SizedBox(height: space.lg),
            _donutCard(stats),
            SizedBox(height: space.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: _ringCard(
                    icon: RbIcons.focus,
                    value: AppTexts.statsDuration(stats.focusSeconds),
                    caption: AppTexts.recapFocusCaption,
                  ),
                ),
                SizedBox(width: space.cardGap),
                Expanded(
                  child: _ringCard(
                    icon: RbIcons.sleep,
                    // Belum ada data tidur; jangan tampilkan angka palsu
                    // (OQ-P99a).
                    value: '–',
                    caption: AppTexts.recapSleepCaption(
                      AppTexts.recapTarget(sleepTarget ?? 480),
                    ),
                  ),
                ),
              ],
            ),
            if (best.isNotEmpty) ...<Widget>[
              SizedBox(height: space.lg),
              SurfaceCard(
                key: const Key('recap_best'),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: RbSize.settingsIconBox,
                      height: RbSize.settingsIconBox,
                      decoration: BoxDecoration(
                        color: colors.softLavender,
                        borderRadius: RbRadius.card,
                      ),
                      child: Icon(
                        RbIcons.bestDay,
                        size: RbSize.iconSmall,
                        color: colors.primary,
                      ),
                    ),
                    SizedBox(width: space.md),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: <InlineSpan>[
                            TextSpan(
                              text: '${AppTexts.recapBestLabel}: ',
                              style: text.small.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(
                              text: AppTexts.recapBest(<String>[
                                for (final int i in best)
                                  AppTexts.statsDayNames[i],
                              ]),
                            ),
                          ],
                        ),
                        style: text.small,
                      ),
                    ),
                  ],
                ),
              ),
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
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(RbIcons.ai, color: colors.primary),
                      SizedBox(width: space.md),
                      Expanded(
                        child: Text(AppTexts.recapAiTitle, style: text.body),
                      ),
                    ],
                  ),
                  SizedBox(height: space.md),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      key: const Key('recap_ai'),
                      onPressed: () => unawaited(context.push(AppRoutes.split)),
                      child: const Text(AppTexts.recapAiAction),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: space.xl),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('recap_share'),
                onPressed: _soon,
                icon: const Icon(RbIcons.share),
                label: const Text(AppTexts.recapShare),
              ),
            ),
            SizedBox(height: space.sm),
            Center(
              child: TextButton(
                key: const Key('recap_close'),
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.home),
                child: const Text(AppTexts.recapClose),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Warna isian per urutan: pekat, lavender, lalu putih (makna tetap dari
  /// teks di legenda, RULE-P052).
  List<Color> _fills() {
    final colors = context.rbColors;
    return <Color>[colors.primary, colors.softLavender, colors.card];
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

    return SurfaceCard(
      key: const Key('recap_donut'),
      color: colors.surfaceAlt,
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
                    builder: (_, double t, _) =>
                        CustomPaint(
                      size: const Size.square(176),
                      painter: _DonutPainter(
                        values: <int>[
                          for (final entry in stats.byCategory) entry.value,
                        ],
                        fills: fills,
                        track: colors.card,
                        progress: t,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text('${stats.done}', style: text.h1),
                      Text(AppTexts.recapDoneLabel, style: text.caption),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: space.lg),
          for (int i = 0; i < stats.byCategory.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: space.md),
              child: Row(
                children: <Widget>[
                  Icon(
                    map[stats.byCategory[i].key] == null
                        ? RbIcons.uncategorized
                        : RbIcons.category(map[stats.byCategory[i].key]!.iconKey),
                    size: RbSize.iconSmall,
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
                  SizedBox(width: space.md),
                  Container(
                    width: space.lg,
                    height: space.lg,
                    decoration: BoxDecoration(
                      color: fills[math.min(i, fills.length - 1)],
                      border: Border.all(color: colors.primary),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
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

  /// Kartu cincin: tanpa target waktu fokus (RULE-P046) dan tanpa angka tidur
  /// palsu, jadi cincin hanya lintasan dengan ikon di tengah.
  Widget _ringCard({
    required IconData icon,
    required String value,
    required String caption,
  }) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: RbSize.progressRing,
            height: RbSize.progressRing,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: 0,
                    strokeWidth: RbSize.progressRingStroke,
                    backgroundColor: colors.border,
                  ),
                ),
                Icon(icon, color: colors.primary),
              ],
            ),
          ),
          SizedBox(height: space.md),
          Text(value, style: text.h3),
          SizedBox(height: space.xs),
          Text(
            caption,
            style: text.caption.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.values,
    required this.fills,
    required this.track,
    this.progress = 1,
  });

  final List<int> values;
  final List<Color> fills;
  final Color track;

  /// 0 sampai 1: seberapa jauh donat sudah terisi.
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const double stroke = 24;
    final Rect rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    final int total = values.fold(0, (a, b) => a + b);
    if (total == 0) {
      canvas.drawArc(rect, 0, 2 * math.pi, false, paint);
      return;
    }
    final double gap = values.length > 1 ? 0.05 : 0;
    double start = -math.pi / 2;
    for (int i = 0; i < values.length; i++) {
      final double sweep = 2 * math.pi * values[i] / total * progress;
      paint.color = fills[math.min(i, fills.length - 1)];
      if (sweep > gap) {
        canvas.drawArc(rect, start + gap / 2, sweep - gap, false, paint);
      }
      start += 2 * math.pi * values[i] / total;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.values != values ||
      old.fills != fills ||
      old.track != track ||
      old.progress != progress;
}
