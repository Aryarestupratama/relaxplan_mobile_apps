import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Tombol bulat bergaris 40dp dengan area sentuh 48dp, untuk stepper
/// (kurang dan tambah). [onPressed] null berarti mati (garis dan ikon
/// memudar). [buttonKey] dipasang pada `IconButton` di dalamnya.
class RoundStepButton extends StatelessWidget {
  const RoundStepButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.buttonKey,
    super.key,
  });

  final Key? buttonKey;
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final bool enabled = onPressed != null;
    final Color ink = enabled ? colors.primary : colors.textMuted;

    return IconButton(
      key: buttonKey,
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: RbSize.touchTarget,
        minHeight: RbSize.touchTarget,
      ),
      onPressed: onPressed,
      icon: Container(
        width: RbSize.circleButton,
        height: RbSize.circleButton,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: enabled ? colors.inputBorder : colors.border,
            width: RbSize.borderWidth,
          ),
        ),
        child: Icon(icon, size: RbSize.iconSmall, color: ink),
      ),
    );
  }
}
