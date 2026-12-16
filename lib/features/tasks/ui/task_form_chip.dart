import 'package:flutter/material.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';

/// Chip pilihan pada formulir tugas (mockup 10): ikon dan teks dalam pil
/// setinggi area sentuh 48dp. Terpilih berlatar lavender bertepi navy; belum
/// terpilih berlatar kartu. Makna tidak bergantung pada warna: teks selalu
/// ada, dan teks panjang turun baris pada skala teks besar.
class TaskFormChip extends StatelessWidget {
  const TaskFormChip({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.selected = false,
    this.iconColor,
    this.semanticsLabel,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool selected;
  final Color? iconColor;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;
    final bool enabled = onTap != null;
    final Color ink = enabled ? colors.primary : colors.textMuted;

    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? colors.softLavender : colors.card,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? colors.primary : colors.border,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: RbSize.touchTarget),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: space.md,
                vertical: space.xs,
              ),
              child: Row(
                children: <Widget>[
                  Icon(icon, size: RbSize.iconSmall, color: iconColor ?? ink),
                  SizedBox(width: space.sm),
                  Flexible(
                    child: Text(
                      label,
                      style: text.small.copyWith(color: ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
