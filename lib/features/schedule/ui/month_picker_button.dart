import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Judul bulan dengan panah turun (mockup 13): membuka pemilih tanggal untuk
/// melompat ke tanggal lain.
class MonthPickerButton extends StatelessWidget {
  const MonthPickerButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  /// Mis. "Desember 2026".
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return Semantics(
      button: true,
      liveRegion: true,
      label: '$label, ${AppTexts.weekStripLabel}',
      excludeSemantics: true,
      onTap: onPressed,
      child: TextButton(
        key: const Key('month_picker_button'),
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: EdgeInsets.symmetric(horizontal: context.rbSpace.xs),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Flexible(
              child: Text(
                label,
                style: context.rbText.body.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(width: context.rbSpace.xs),
            Icon(RbIcons.expand, size: RbSize.iconSmall, color: colors.primary),
          ],
        ),
      ),
    );
  }
}
