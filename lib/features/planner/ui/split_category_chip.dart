import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Chip kategori Bagi dengan AI: pil bertepi dengan titik warna kategori.
/// Terpilih: latar lembut, tepi tebal, dan teks tebal (bukan warna saja,
/// RULE-P052). Area sentuh 48dp.
class SplitCategoryChip extends StatelessWidget {
  const SplitCategoryChip({
    required this.label,
    required this.dotColor,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final Color dotColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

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
                  color: selected ? colors.primary : colors.border,
                  width: selected
                      ? RbSize.borderWidthSelected
                      : RbSize.borderWidth,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: RbSize.categoryDot,
                    height: RbSize.categoryDot,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: space.sm),
                  Flexible(
                    child: Text(
                      label,
                      style: context.rbText.small.copyWith(
                        color: colors.primary,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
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
