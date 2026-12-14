import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Baris Penyiapan (SCR-P07, mockup O5): kotak ikon pastel, judul, satu
/// kalimat penjelasan, dan [trailing] di kanan. Dasar bagi baris izin
/// notifikasi dan baris jam tidur; hanya tampilan.
class SetupRow extends StatelessWidget {
  const SetupRow({
    required this.icon,
    required this.iconBackground,
    required this.title,
    required this.hint,
    required this.trailing,
    super.key,
  });

  final IconData icon;
  final Color iconBackground;
  final String title;
  final String hint;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return Padding(
      padding: EdgeInsets.all(space.cardPadding),
      child: Row(
        children: <Widget>[
          ExcludeSemantics(
            child: Container(
              width: RbSize.settingsIconBox,
              height: RbSize.settingsIconBox,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: RbRadius.card,
              ),
              child: Icon(icon, size: RbSize.iconSmall, color: colors.primary),
            ),
          ),
          SizedBox(width: space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: text.body.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  hint,
                  style: text.small.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          ),
          SizedBox(width: space.sm),
          trailing,
        ],
      ),
    );
  }
}
