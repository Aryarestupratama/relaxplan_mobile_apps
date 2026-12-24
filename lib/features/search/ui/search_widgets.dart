import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Pil saringan dan pencarian terakhir (mockup Pencarian). Terpilih ditandai
/// latar lavender, tepi, teks tebal, dan status `selected` (RULE-P052).
class SearchPill extends StatelessWidget {
  const SearchPill({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;
    final IconData? leading = icon;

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
          constraints: const BoxConstraints(
            minHeight: RbSize.touchTarget,
            minWidth: RbSize.touchTarget,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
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
                  width: RbSize.borderWidth,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (leading != null) ...<Widget>[
                    Icon(
                      leading,
                      size: RbSize.iconSmall,
                      color: colors.primary,
                    ),
                    SizedBox(width: space.xs),
                  ],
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

/// Kotak lavender berisi ikon (pintasan dan lampiran).
class SearchIconBox extends StatelessWidget {
  const SearchIconBox(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    return Container(
      width: RbSize.settingsIconBox,
      height: RbSize.settingsIconBox,
      decoration: BoxDecoration(
        color: colors.soft,
        borderRadius: RbRadius.input,
      ),
      child: Icon(icon, size: RbSize.iconSmall, color: colors.primary),
    );
  }
}
