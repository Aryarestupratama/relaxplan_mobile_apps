import 'dart:math' as math;

import 'package:relaxplan/features/stats/ui/stats_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/shared/widgets/count_up.dart';

/// Satu angka ringkasan pada [StatsMetricRow].
typedef StatsMetric = ({
  Key key,
  IconData icon,
  String label,
  String value,
  VoidCallback? onTap,
});

/// Deretan angka ringkasan bergaris pemisah; dipakai tampilan Minggu ini dan
/// Bulan ini (mockup 43).
class StatsMetricRow extends StatelessWidget {
  const StatsMetricRow({required this.items, super.key});

  final List<StatsMetric> items;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    // Kartu pertama tinggi di kiri, sisanya bertumpuk di kanan (mockup 43).
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: space.sm,
        children: <Widget>[
          Expanded(child: _tile(context, items.first, tall: true)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: space.sm,
              children: <Widget>[
                for (final StatsMetric m in items.skip(1))
                  _tile(context, m, tall: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, StatsMetric m, {required bool tall}) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Widget icon = Container(
      width: RbSize.settingsIconBox,
      height: RbSize.settingsIconBox,
      decoration: BoxDecoration(
        color: tall ? colors.soft : colors.surfaceAlt,
        borderRadius: RbRadius.input,
      ),
      child: Icon(m.icon, size: RbSize.iconSmall, color: colors.primary),
    );
    final Widget value = FittedBox(
      fit: BoxFit.scaleDown,
      child: int.tryParse(m.value) == null
          ? Text(m.value, style: text.h3)
          : CountUp(value: int.parse(m.value), style: tall ? text.h1 : text.h3),
    );
    final Widget label = Text(m.label, style: text.caption);
    final Widget words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[value, label],
    );

    return Semantics(
      button: m.onTap != null,
      child: StatsPanel(
        padding: EdgeInsets.zero,
        child: InkWell(
          key: m.key,
          onTap: m.onTap,
          child: Padding(
            padding: EdgeInsets.all(space.md),
            child: tall
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: space.md,
                    children: <Widget>[icon, words],
                  )
                : Row(
                    spacing: space.sm,
                    children: <Widget>[
                      icon,
                      Expanded(child: words),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class StatsCategoryCard extends ConsumerWidget {
  const StatsCategoryCard({required this.entries, super.key});

  final List<MapEntry<String?, int>> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Map<String, Category> map = ref.watch(categoryMapProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(AppTexts.statsPerCategory, style: text.h3),
        SizedBox(height: space.md),
        // Batang tumbuh dari kiri saat kartu muncul.
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: RbMotion.resolve(context, RbMotion.appearLong),
          curve: RbMotion.appear,
          builder: (BuildContext context, double t, Widget? child) => ClipRect(
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: t,
              child: child,
            ),
          ),
          child: Row(
            children: <Widget>[
              for (final entry in entries)
                Expanded(
                  flex: entry.value,
                  child: Container(
                    height: space.sm,
                    margin: EdgeInsets.only(right: space.xs),
                    decoration: BoxDecoration(
                      color: colors
                          .chartFills[math.min(entries.indexOf(entry), 2)],
                      borderRadius: RbRadius.pill,
                    ),
                  ),
                ),
            ],
          ),
        ),
        for (final (int i, MapEntry<String?, int> entry)
            in entries.indexed) ...<Widget>[
          if (i > 0) Divider(height: 1, color: colors.border),
          Padding(
            padding: EdgeInsets.symmetric(vertical: space.md),
            child: Row(
              children: <Widget>[
                Container(
                  width: space.sm,
                  height: space.sm,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.chartFills[math.min(i, 2)],
                  ),
                ),
                SizedBox(width: space.sm),
                Expanded(
                  child: Text(
                    map[entry.key]?.name ?? AppTexts.statsNoCategory,
                    style: text.small,
                  ),
                ),
                Text(AppTexts.statsTaskCount(entry.value), style: text.caption),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
