import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Baris angka ringkasan (tugas selesai, waktu fokus, rata-rata tidur);
/// dipakai tampilan Minggu ini dan Bulan ini.
class StatsMetricTile extends StatelessWidget {
  const StatsMetricTile({
    required this.icon,
    required this.tint,
    required this.label,
    required this.value,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final Color tint;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;
    return Padding(
      padding: EdgeInsets.only(bottom: space.sm),
      child: SurfaceCard(
        onTap: onTap,
        child: Row(
          children: <Widget>[
            Container(
              padding: EdgeInsets.all(space.sm),
              decoration: BoxDecoration(
                color: tint,
                borderRadius: RbRadius.card,
              ),
              child: Icon(icon, color: context.rbColors.primary),
            ),
            SizedBox(width: space.md),
            Expanded(child: Text(label, style: context.rbText.small)),
            Text(value, style: context.rbText.h3),
            SizedBox(width: space.sm),
            const Icon(RbIcons.chevronRight),
          ],
        ),
      ),
    );
  }
}

/// Kartu "Berdasarkan kategori": bar bersegmen dan daftar jumlah.
class StatsCategoryCard extends ConsumerWidget {
  const StatsCategoryCard({
    required this.entries,
    this.flat = false,
    super.key,
  });

  final List<MapEntry<String?, int>> entries;

  /// Tanpa kartu dan ikon kategori, baris dipisah garis (mockup 43).
  final bool flat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Map<String, Category> map = ref.watch(categoryMapProvider);

    final Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(AppTexts.statsPerCategory, style: text.h3),
        SizedBox(height: space.md),
        Row(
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
        for (final (int i, MapEntry<String?, int> entry)
            in entries.indexed) ...<Widget>[
          if (flat && i > 0) Divider(height: 1, color: colors.border),
          Padding(
            padding: flat
                ? EdgeInsets.symmetric(vertical: space.md)
                : EdgeInsets.only(top: space.md),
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
                if (!flat) ...<Widget>[
                  Icon(
                    map[entry.key] == null
                        ? RbIcons.uncategorized
                        : RbIcons.category(map[entry.key]!.iconKey),
                    size: RbSize.iconSmall,
                  ),
                  SizedBox(width: space.sm),
                ],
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
    return flat ? content : SurfaceCard(child: content);
  }
}
