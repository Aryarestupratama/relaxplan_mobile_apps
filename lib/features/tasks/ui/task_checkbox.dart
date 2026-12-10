import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_motion.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Kotak centang bulat pada kartu tugas: 24dp tampak, area sentuh 48dp
/// (CMP-P03). Makna centang juga tersedia sebagai label pembaca layar.
class TaskCheckbox extends StatelessWidget {
  const TaskCheckbox({
    super.key,
    required this.checked,
    required this.label,
    required this.onChanged,
  });

  final bool checked;

  /// Label pembaca layar, mis. "Tandai selesai: Laporan".
  final String label;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;

    // `container: true` menjadikannya node semantik sendiri; tanpa itu label
    // dan aksinya melebur ke kartu yang dapat diketuk di sekitarnya.
    return Semantics(
      container: true,
      button: true,
      checked: checked,
      label: label,
      excludeSemantics: true,
      onTap: onChanged,
      child: InkResponse(
        onTap: onChanged,
        radius: RbSize.touchTarget / 2,
        child: SizedBox(
          width: RbSize.touchTarget,
          height: RbSize.touchTarget,
          child: Center(
            child: AnimatedContainer(
              duration: RbMotion.resolve(context, RbMotion.check),
              curve: RbMotion.curve,
              width: RbSize.checkbox,
              height: RbSize.checkbox,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: checked ? colors.primary : colors.card,
                border: Border.all(
                  color: checked ? colors.primary : colors.inputBorder,
                  width: RbSize.borderWidthSelected,
                ),
              ),
              child: checked
                  ? Icon(
                      RbIcons.check,
                      size: RbSize.iconSmall,
                      color: colors.onPrimary,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
