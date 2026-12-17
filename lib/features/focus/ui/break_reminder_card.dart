import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu pengingat istirahat (CMP-P22, FR-P024; mockup 27): ikon garis,
/// judul, dan tombol centang bulat. Hanya penanda tampilan: mencentang tidak
/// mengubah data apa pun dan tidak ada yang wajib.
class BreakReminderCard extends StatelessWidget {
  const BreakReminderCard({
    super.key,
    required this.icon,
    required this.title,
    required this.checked,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final bool checked;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return SurfaceCard(
      child: Row(
        children: <Widget>[
          Icon(icon, color: colors.primary),
          SizedBox(width: space.md),
          Expanded(child: Text(title, style: text.h3)),
          TaskCheckbox(
            checked: checked,
            label: AppTexts.focusBreakMark(title),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
