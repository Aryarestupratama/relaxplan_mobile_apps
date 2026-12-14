import 'package:flutter/material.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_context.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_size.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';
import 'package:relaxplan/shared/widgets/surface_card.dart';

/// Dua kartu "Tanggal" dan "Waktu" sebaris di Detail tugas (mockup 15).
/// Tanggal dari tenggat; waktu dari blok jam (mulai sampai selesai) atau jam
/// tenggat. Kartu yang datanya tidak ada tidak ditampilkan.
class TaskDetailWhen extends StatelessWidget {
  const TaskDetailWhen({super.key, required this.task, required this.now});

  final Task task;
  final DateTime now;

  /// Teks waktu: "10.30–12.30", "10.30" (hanya mulai), atau jam tenggat.
  static String? timeText(Task task) {
    final String? start = task.startTime;
    final String? end = task.endTime;
    if (start != null) {
      return end == null
          ? TaskLabels.time(start)
          : '${TaskLabels.time(start)}–${TaskLabels.time(end)}';
    }
    final String? due = task.dueTime;
    return due == null ? null : TaskLabels.time(due);
  }

  @override
  Widget build(BuildContext context) {
    final String? date = task.dueDate;
    final String? time = timeText(task);
    if (date == null && time == null) {
      return const SizedBox.shrink();
    }
    final space = context.rbSpace;

    return Wrap(
      spacing: space.sm,
      runSpacing: space.sm,
      children: <Widget>[
        if (date != null)
          _WhenCard(
            key: const Key('task_detail_date'),
            icon: RbIcons.calendar,
            label: AppTexts.detailDateLabel,
            value: TaskLabels.shortFormDate(date, now: now),
          ),
        if (time != null)
          _WhenCard(
            key: const Key('task_detail_time'),
            icon: RbIcons.clock,
            label: AppTexts.detailTimeLabel,
            value: time,
          ),
      ],
    );
  }
}

class _WhenCard extends StatelessWidget {
  const _WhenCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbColors;
    final text = context.rbText;
    final space = context.rbSpace;

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: RbSize.detailWhenCardMin),
      child: IntrinsicWidth(
        child: Semantics(
          container: true,
          label: '$label: $value',
          excludeSemantics: true,
          child: SurfaceCard(
            child: Row(
              children: <Widget>[
                Icon(icon, size: RbSize.iconSmall, color: colors.primary),
                SizedBox(width: space.sm),
                // Flexible: pada teks 200% nilai turun baris, tidak meluap.
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(label, style: text.caption),
                      Text(
                        value,
                        style: text.body.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
