import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Pil "Hari ini" pada Jadwal minggu (mockup 13), tampil bila hari terpilih
/// bukan hari ini.
class TodayButton extends StatelessWidget {
  const TodayButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return TextButton.icon(
      key: const Key('week_today'),
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: colors.card,
        foregroundColor: colors.primary,
        side: BorderSide(color: colors.border, width: RbSize.borderWidth),
        padding: EdgeInsets.symmetric(horizontal: context.rbSpace.md),
      ),
      icon: const Icon(RbIcons.calendar, size: RbSize.iconSmall),
      label: const Text(AppTexts.today),
    );
  }
}
