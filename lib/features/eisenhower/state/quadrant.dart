import 'package:flutter/widgets.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Empat kuadran Eisenhower (FR-P040, Fase 4).
enum Quadrant { doNow, schedule, quick, reduce }

/// Aturan SEMENTARA untuk pratinjau UI (OQ-P104): belum ada penilaian
/// Penting dan Mendesak di data. Penting = prioritas bukan Rendah;
/// mendesak = tenggat paling lambat besok. Diganti setelah FR-nya ada.
Quadrant quadrantOf(
  Task task, {
  required DayClock clock,
  required DateTime now,
}) {
  final String? due = task.dueDate;
  final String tomorrow = clock.displayDate(now.add(const Duration(days: 1)));
  final bool urgent = due != null && due.compareTo(tomorrow) <= 0;
  final bool important = task.priority != TaskPriority.low;
  return quadrantFrom(important: important, urgent: urgent);
}

Quadrant quadrantFrom({required bool important, required bool urgent}) {
  if (important) {
    return urgent ? Quadrant.doNow : Quadrant.schedule;
  }
  return urgent ? Quadrant.quick : Quadrant.reduce;
}

String quadrantName(Quadrant q) => switch (q) {
  Quadrant.doNow => AppTexts.quadrantDoNowName,
  Quadrant.schedule => AppTexts.quadrantSchedule,
  Quadrant.quick => AppTexts.quadrantQuickName,
  Quadrant.reduce => AppTexts.quadrantReduce,
};

String quadrantHint(Quadrant q) => switch (q) {
  Quadrant.doNow => AppTexts.quadrantDoNowHint,
  Quadrant.schedule => AppTexts.quadrantScheduleHint,
  Quadrant.quick => AppTexts.quadrantQuickHint,
  Quadrant.reduce => AppTexts.quadrantReduceHint,
};

IconData quadrantIcon(Quadrant q) => switch (q) {
  Quadrant.doNow => RbIcons.quadrantDo,
  Quadrant.schedule => RbIcons.calendar,
  Quadrant.quick => RbIcons.quadrantQuick,
  Quadrant.reduce => RbIcons.quadrantReduce,
};
