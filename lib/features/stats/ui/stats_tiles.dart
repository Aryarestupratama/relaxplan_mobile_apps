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
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Column(
      children: <Widget>[
        Divider(height: 1, color: colors.border),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final (int i, StatsMetric m) in items.indexed) ...<Widget>[
                if (i > 0) VerticalDivider(width: 1, color: colors.border),
                Expanded(
                  child: Semantics(
                    button: true,
                    child: InkWell(
                      key: m.key,
                      onTap: m.onTap,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: space.md),
                        child: Column(
                          children: <Widget>[
                            Icon(
                              m.icon,
                              size: RbSize.iconSmall,
                              color: colors.primary,
                            ),
                            SizedBox(height: space.xs),
                            FittedBox(
                              child: int.tryParse(m.value) == null
                                  ? Text(m.value, style: text.h3)
                                  : CountUp(
                                      value: int.parse(m.value),
                                      style: text.h3,
                                    ),
                            ),
                            Text(
                              m.label,
                              textAlign: TextAlign.center,
                              style: text.caption,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Divider(height: 1, color: colors.border),
      ],
    );
  }
}

/// "Berdasarkan kategori": bar bersegmen dan daftar jumlah (mockup 43).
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
                      color: colors.primary,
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
                    color: map[entry.key] == null
                        ? colors.textMuted
                        : colors.categoryDot(map[entry.key]!.colorKey),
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
