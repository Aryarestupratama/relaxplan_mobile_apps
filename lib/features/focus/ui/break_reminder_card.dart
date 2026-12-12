import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/ui/task_checkbox.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Kartu pengingat istirahat (CMP-P22, FR-P024): kotak ikon pastel, judul,
/// satu baris keterangan, dan tombol centang bulat. Hanya penanda tampilan:
/// mencentang tidak mengubah data apa pun dan tidak ada yang wajib.
class BreakReminderCard extends StatelessWidget {
  const BreakReminderCard({
    super.key,
    required this.icon,
    required this.iconBackground,
    required this.title,
    required this.body,
    required this.checked,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconBackground;
  final String title;
  final String body;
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
          Container(
            width: RbSize.settingsIconBox,
            height: RbSize.settingsIconBox,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: RbRadius.card,
            ),
            child: Icon(icon, color: colors.primary),
          ),
          SizedBox(width: space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: text.h3),
                Text(
                  body,
                  style: text.small.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          ),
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
