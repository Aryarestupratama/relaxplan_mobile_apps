import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/planner/ui/split_labels.dart';

/// Baris "Estimasi (opsional)": ikon jam pasir, nilai, dan panah. Ketukan
/// membuka sheet Estimasi yang sama dengan formulir tugas.
class SplitEstimateField extends StatelessWidget {
  const SplitEstimateField({
    required this.minutes,
    required this.onTap,
    super.key,
  });

  /// `null` berarti belum diatur.
  final int? minutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final int? current = minutes;
    final String value = current == null
        ? AppTexts.estimateUnset
        : SplitLabels.perDay(current);

    return Semantics(
      button: true,
      label: '${AppTexts.splitEstimateFieldLabel}, $value',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: RbRadius.input,
        child: Container(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          padding: EdgeInsets.symmetric(
            horizontal: space.md,
            vertical: space.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: RbRadius.input,
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                RbIcons.estimate,
                size: RbSize.iconSmall,
                color: colors.primary,
              ),
              SizedBox(width: space.md),
              Expanded(
                child: Text(
                  value,
                  style: text.body.copyWith(
                    color: current == null ? colors.textMuted : colors.primary,
                  ),
                ),
              ),
              Icon(
                RbIcons.chevronRight,
                size: RbSize.iconSmall,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
