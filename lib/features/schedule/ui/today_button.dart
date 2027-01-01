import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';

/// Pil "Hari ini" pada Jadwal minggu (mockup 13), tampil bila hari terpilih
/// bukan hari ini.
class TodayButton extends StatelessWidget {
  const TodayButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    return TextButton(
      key: const Key('week_today'),
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: colors.tint,
        foregroundColor: colors.primary,
        shape: const StadiumBorder(),
        textStyle: context.rbText.small.copyWith(fontWeight: FontWeight.w600),
        padding: EdgeInsets.symmetric(horizontal: context.rbSpace.sm),
      ),
      child: const Text(AppTexts.today),
    );
  }
}
