import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_shadow.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Baris chip filter kategori Beranda (mockup 8): "Semua" lalu satu chip
/// per kategori dengan titik warna. Memfilter daftar di tempat; pilihan
/// tidak disimpan. Terpilih ditandai latar lavender, tepi, dan teks tebal,
/// serta status `selected` untuk pembaca layar (RULE-P052).
class HomeCategoryChips extends StatelessWidget {
  const HomeCategoryChips({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    this.floating = false,
  });

  /// Chip putih berbayang tanpa garis; yang terpilih bertepi navy (daftar
  /// Catatan, mockup 32).
  final bool floating;

  final List<Category> categories;

  /// Id kategori terpilih; null berarti "Semua".
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final space = context.rbSpace;

    final List<Widget> chips = <Widget>[
      _Chip(
        label: AppTexts.homeCategoryAll,
        selected: selectedId == null,
        floating: floating,
        onTap: () => onSelected(null),
      ),
      for (final Category category in categories)
        _Chip(
          label: category.name,
          dot: context.rbColors.categoryDot(category.colorKey),
          selected: selectedId == category.id,
          floating: floating,
          onTap: () => onSelected(category.id),
        ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // Bayangan chip tidak terpotong.
      clipBehavior: floating ? Clip.none : Clip.hardEdge,
      child: Row(spacing: space.sm, children: chips),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.floating,
    this.dot,
  });

  final bool floating;

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final Color? dotColor = dot;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: RbRadius.pill,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Center(
            widthFactor: 1,
            child: Container(
              constraints: const BoxConstraints(minHeight: RbSize.chipHeight),
              padding: EdgeInsets.symmetric(
                horizontal: space.md,
                vertical: space.xs,
              ),
              decoration: BoxDecoration(
                color: selected ? colors.soft : colors.card,
                borderRadius: RbRadius.pill,
                border: Border.all(
                  color: !selected
                      ? (floating ? Colors.transparent : colors.border)
                      : floating
                      ? colors.primary
                      : colors.soft,
                  width: RbSize.borderWidth,
                ),
                boxShadow: floating ? RbShadow.card(colors) : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (dotColor != null) ...<Widget>[
                    Container(
                      width: RbSize.categoryDot,
                      height: RbSize.categoryDot,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: space.sm),
                  ],
                  Text(
                    label,
                    style: text.small.copyWith(
                      color: colors.primary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
