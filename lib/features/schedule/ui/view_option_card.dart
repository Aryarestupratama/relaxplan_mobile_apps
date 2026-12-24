import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/app_chip.dart';

/// Satu kartu pilihan di sheet "Pilih tampilan" (mockup 16 dan 20): kotak
/// ikon lavender (putih bila kartu terpilih), judul, keterangan, dan lingkaran pilihan di kanan.
///
/// Bila [onTap] kosong, pilihan belum tersedia: kartu tidak dapat disentuh,
/// lingkaran pilihan diganti chip "Segera hadir" (makna tidak hanya lewat
/// warna, RULE-P052).
class ViewOptionCard extends StatelessWidget {
  const ViewOptionCard({
    super.key,
    required this.icon,
    required this.iconBackground,
    required this.title,
    required this.hint,
    required this.selected,
    this.onTap,
    this.badge,
    this.flat = false,
  });

  final IconData icon;

  /// Latar kotak ikon; kartu terpilih memakai warna kartu (mockup 20).
  final Color iconBackground;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback? onTap;

  /// Chip kecil di samping judul, mis. "Bawaan" (sheet Tampilan Jadwal).
  final String? badge;

  /// Gaya baris datar sheet "Pilih tampilan": tanpa garis tepi dan kotak
  /// ikon; yang terpilih berlatar lavender dan bercentang.
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final VoidCallback? tap = onTap;
    final bool enabled = tap != null;
    final TextStyle titleStyle = flat
        ? text.h3.copyWith(fontSize: 16)
        : text.h3;

    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: enabled
          ? '$title${badge == null ? '' : ' ($badge)'}. $hint'
          : '$title. $hint ${AppTexts.viewSoon}.',
      excludeSemantics: true,
      onTap: tap,
      child: InkWell(
        onTap: tap,
        borderRadius: RbRadius.card,
        child: Container(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          padding: EdgeInsets.all(space.md),
          decoration: BoxDecoration(
            color: selected ? colors.soft : colors.card,
            borderRadius: RbRadius.card,
            border: flat
                ? null
                : Border.all(
                    color: selected ? colors.primary : colors.border,
                    width: selected
                        ? RbSize.borderWidthSelected
                        : RbSize.borderWidth,
                  ),
          ),
          child: Row(
            children: <Widget>[
              if (flat)
                Icon(icon, size: RbSize.iconSmall, color: colors.primary)
              else
                Container(
                  width: RbSize.settingsIconBox,
                  height: RbSize.settingsIconBox,
                  decoration: BoxDecoration(
                    color: selected ? colors.card : iconBackground,
                    borderRadius: RbRadius.card,
                  ),
                  child: Icon(icon, size: RbSize.icon, color: colors.primary),
                ),
              SizedBox(width: space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (badge == null)
                      Text(title, style: titleStyle)
                    else
                      Wrap(
                        spacing: space.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(title, style: titleStyle),
                          AppChip(label: badge!, dense: true),
                        ],
                      ),
                    Text(hint, style: flat ? text.caption : text.small),
                    if (!enabled) ...<Widget>[
                      SizedBox(height: space.xs),
                      const AppChip(label: AppTexts.viewSoon, dense: true),
                    ],
                  ],
                ),
              ),
              if (enabled) ...<Widget>[
                SizedBox(width: space.sm),
                if (!flat)
                  _RadioMark(selected: selected)
                else if (selected)
                  Icon(
                    RbIcons.check,
                    size: RbSize.iconSmall,
                    color: colors.primary,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    return Container(
      width: RbSize.checkbox,
      height: RbSize.checkbox,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? colors.primary : colors.card,
        border: Border.all(
          color: selected ? colors.primary : colors.inputBorder,
          width: RbSize.borderWidth,
        ),
      ),
      child: selected
          ? Icon(RbIcons.check, size: RbSize.iconSmall, color: colors.onPrimary)
          : null,
    );
  }
}
