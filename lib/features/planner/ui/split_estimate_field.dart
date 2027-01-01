import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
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
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: space.lg,
              vertical: space.xs,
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
                    AppTexts.splitEstimateFieldLabel,
                    style: text.small.copyWith(color: colors.text),
                  ),
                ),
                SizedBox(width: space.sm),
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: text.small.copyWith(
                      color: current == null ? colors.textMuted : colors.text,
                    ),
                  ),
                ),
                SizedBox(width: space.xs),
                Icon(
                  RbIcons.chevronRight,
                  size: RbSize.iconStatus,
                  color: colors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
