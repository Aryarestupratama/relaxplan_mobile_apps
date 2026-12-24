import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';

/// Baris pengingat istirahat (CMP-P22, FR-P024; mockup 27): ikon garis,
/// judul, dan tombol centang bulat. Hanya penanda tampilan: mencentang tidak
/// mengubah data apa pun dan tidak ada yang wajib.
class BreakReminderCard extends StatelessWidget {
  const BreakReminderCard({
    super.key,
    required this.icon,
    required this.title,
    required this.checked,
    required this.onChanged,
    this.divider = true,
  });

  final IconData icon;
  final String title;
  final bool checked;
  final VoidCallback onChanged;

  /// Garis tipis di bawah baris (mati pada baris terakhir).
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider
            ? Border(
                bottom: BorderSide(
                  color: colors.hairline,
                  width: RbSize.borderWidth,
                ),
              )
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: space.xs),
        child: Row(
          children: <Widget>[
            Icon(icon, size: RbSize.iconSmall, color: colors.primary),
            SizedBox(width: space.sm),
            Expanded(child: Text(title, style: text.body)),
            TaskCheckbox(
              checked: checked,
              label: AppTexts.focusBreakMark(title),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
