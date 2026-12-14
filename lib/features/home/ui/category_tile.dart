import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Ubin kategori (CMP-P04): kartu pastel dengan ikon di lingkaran putih dan
/// jumlah tugas belum selesai di baris atas, nama di bawahnya (mockup B).
/// Teks tetap navy di atas pastel (RULE-P052).
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.count,
    required this.onTap,
  });

  final Category category;

  /// Jumlah tugas belum selesai di kategori ini.
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Semantics(
      button: true,
      label: AppTexts.categoryTileLabel(category.name, count),
      excludeSemantics: true,
      onTap: onTap,
      child: SizedBox(
        width: RbSize.categoryTileWidth,
        child: SurfaceCard(
          color: colors.categoryBackground(category.colorKey),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Wrap: pada teks besar jumlah turun ke bawah ikon.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: space.xs,
                children: <Widget>[
                  Container(
                    width: RbSize.categoryTileIconCircle,
                    height: RbSize.categoryTileIconCircle,
                    decoration: BoxDecoration(
                      color: colors.card,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      RbIcons.category(category.iconKey),
                      size: RbSize.iconSmall,
                      color: colors.primary,
                    ),
                  ),
                  Text(
                    AppTexts.categoryTaskCount(count),
                    style: text.caption.copyWith(color: colors.primary),
                  ),
                ],
              ),
              SizedBox(height: space.sm),
              Text(
                category.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.small.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
