import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Pil jam tidur di Penyiapan (mockup O5): jam dengan panah kecil di
/// kanannya; mengetuknya membuka pemilih jam lewat [onTap].
class SetupBedtimePill extends StatelessWidget {
  const SetupBedtimePill({
    required this.bedtime,
    required this.onTap,
    super.key,
  });

  /// `HH:mm` mengambang.
  final String bedtime;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final String shown = AppTexts.clockText(bedtime);

    return Semantics(
      button: true,
      label: '${AppTexts.sleepBedtimeLabel}, $shown',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: RbRadius.pill,
        child: Container(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          padding: EdgeInsets.symmetric(horizontal: space.lg),
          decoration: BoxDecoration(
            borderRadius: RbRadius.pill,
            border: Border.all(
              color: colors.inputBorder,
              width: RbSize.borderWidth,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(shown, style: text.body),
              SizedBox(width: space.xs),
              Icon(
                RbIcons.expand,
                size: RbSize.iconSmall,
                color: colors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
