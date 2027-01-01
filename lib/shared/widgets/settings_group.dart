import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/shared/widgets/soft_panel.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kelompok pengaturan (CMP-P13): label keterangan di atas, lalu kartu putih
/// berisi baris-baris yang dipisah garis tipis.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({
    super.key,
    required this.label,
    required this.rows,
    this.plain = false,
  });

  final String label;
  final List<Widget> rows;

  /// Panel putih berbayang tanpa garis tepi (mockup 36).
  final bool plain;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    final List<Widget> children = <Widget>[];
    for (int i = 0; i < rows.length; i++) {
      if (i > 0) {
        children.add(
          Divider(
            height: RbSize.borderWidth,
            thickness: RbSize.borderWidth,
            color: colors.hairline,
          ),
        );
      }
      children.add(rows[i]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(left: space.xs, bottom: space.sm),
          child: Semantics(
            header: true,
            child: Text(
              label,
              style: context.rbText.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        ),
        if (plain)
          SoftPanel(child: Column(children: children))
        else
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(children: children),
          ),
      ],
    );
  }
}
