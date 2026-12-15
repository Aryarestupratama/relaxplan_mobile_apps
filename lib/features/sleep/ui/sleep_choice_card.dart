import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';

/// Satu kartu pilihan di dialog bentrok jam tidur (mockup 28): judul dan
/// keterangan di tengah, chip penanda opsional, dan lingkaran centang di
/// kanan saat terpilih.
///
/// Terpilih ditandai tepi 2dp, latar lavender, dan centang, bukan warna
/// saja (RULE-P052); pembaca layar mendapat `selected`.
class SleepChoiceCard extends StatelessWidget {
  const SleepChoiceCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    required this.semanticsLabel,
    this.hint,
    this.badge,
  });

  final String title;
  final String? hint;

  /// Penanda singkat di bawah judul (mis. "Disarankan"), dengan ikon AI.
  final String? badge;
  final bool selected;
  final VoidCallback onTap;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String? hintText = hint;
    final String? badgeText = badge;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: RbRadius.card,
        child: Container(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          padding: EdgeInsets.all(space.md),
          decoration: BoxDecoration(
            color: selected ? colors.softLavender : colors.card,
            borderRadius: RbRadius.card,
            border: Border.all(
              color: selected ? colors.primary : colors.border,
              width: selected ? RbSize.borderWidthSelected : RbSize.borderWidth,
            ),
          ),
          child: Row(
            children: <Widget>[
              // Ruang kiri selebar tanda centang agar teks tetap di tengah.
              const SizedBox(width: RbSize.checkbox),
              SizedBox(width: space.sm),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(title, style: text.h3, textAlign: TextAlign.center),
                    if (badgeText != null) ...<Widget>[
                      SizedBox(height: space.xs),
                      AppChip(
                        label: badgeText,
                        icon: RbIcons.ai,
                        background: colors.softMint,
                        dense: true,
                      ),
                    ],
                    if (hintText != null) ...<Widget>[
                      SizedBox(height: space.xs),
                      Text(
                        hintText,
                        style: text.small,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: space.sm),
              SizedBox(
                width: RbSize.checkbox,
                height: RbSize.checkbox,
                child: selected
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.primary,
                        ),
                        child: Icon(
                          RbIcons.check,
                          size: RbSize.iconSmall,
                          color: colors.onPrimary,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
