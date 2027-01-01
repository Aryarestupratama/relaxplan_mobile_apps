import 'package:flutter/material.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_radius.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';

/// Pil prioritas berbendera (Eisenhower dan Kanban). Prioritas selalu
/// ditulis, bukan hanya warna (RULE-P052).
class PriorityPill extends StatelessWidget {
  const PriorityPill({super.key, required this.priority, this.filled = false});

  final int priority;

  /// Latar abu tanpa garis (Eisenhower, Kanban, Daftar).
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final space = context.rbSpace;

    return Semantics(
      label: AppTexts.homePriorityLabel(TaskLabels.priority(priority)),
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: space.sm, vertical: space.xs),
        decoration: BoxDecoration(
          color: filled ? colors.surfaceAlt : null,
          border: filled ? null : Border.all(color: colors.hairline),
          borderRadius: RbRadius.pill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              RbIcons.flagFilled,
              size: RbSize.iconStatus,
              color: colors.priorityStrip(priority),
            ),
            SizedBox(width: space.xs),
            Text(TaskLabels.priority(priority), style: context.rbText.caption),
          ],
        ),
      ),
    );
  }
}
