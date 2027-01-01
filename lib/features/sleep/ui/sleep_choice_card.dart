import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Satu baris pilihan di dialog bentrok jam tidur: judul dan keterangan di
/// kiri, lingkaran pilihan di kanan.
///
/// Terpilih ditandai lingkaran bercentang, bukan warna saja (RULE-P052);
/// pembaca layar mendapat `selected`.
class SleepChoiceCard extends StatelessWidget {
  const SleepChoiceCard({
    super.key,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
    required this.semanticsLabel,
  });

  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? colors.soft : colors.surfaceAlt,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: space.md,
                vertical: space.sm,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: text.small.copyWith(
                            color: colors.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(hint, style: text.caption),
                      ],
                    ),
                  ),
                  SizedBox(width: space.sm),
                  Container(
                    width: RbSize.checkbox,
                    height: RbSize.checkbox,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? colors.primary : colors.card,
                      border: Border.all(
                        color: selected ? colors.primary : colors.inputBorder,
                      ),
                    ),
                    child: selected
                        ? Icon(
                            RbIcons.check,
                            size: RbSize.iconStatus,
                            color: colors.onPrimary,
                          )
                        : null,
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
