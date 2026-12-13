import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Satu baris: label, nilai, dan tombol kurang serta tambah (48dp). Dipakai
/// sheet "Fokus dan jeda" (TASK-P076) dan target tidur (TASK-P077).
///
/// Kunci: `<keyPrefix>_value`, `<keyPrefix>_decrease`, `<keyPrefix>_increase`.
class StepperRow extends StatelessWidget {
  const StepperRow({
    required this.keyPrefix,
    required this.label,
    required this.valueText,
    required this.onDecrease,
    required this.onIncrease,
    super.key,
  });

  final String keyPrefix;
  final String label;
  final String valueText;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final text = context.rbText;
    final colors = context.rbColors;

    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label, style: text.body),
              Text(
                valueText,
                key: Key('${keyPrefix}_value'),
                style: text.small.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
        ),
        IconButton(
          key: Key('${keyPrefix}_decrease'),
          tooltip: AppTexts.settingsFocusDecrease(label),
          constraints: const BoxConstraints(
            minWidth: RbSize.touchTarget,
            minHeight: RbSize.touchTarget,
          ),
          onPressed: onDecrease,
          icon: Icon(RbIcons.minus, color: colors.primary),
        ),
        IconButton(
          key: Key('${keyPrefix}_increase'),
          tooltip: AppTexts.settingsFocusIncrease(label),
          constraints: const BoxConstraints(
            minWidth: RbSize.touchTarget,
            minHeight: RbSize.touchTarget,
          ),
          onPressed: onIncrease,
          icon: Icon(RbIcons.add, color: colors.primary),
        ),
      ],
    );
  }
}
