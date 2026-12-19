import 'package:flutter/widgets.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Empat kuadran Eisenhower (FR-P040, Fase 4).
enum Quadrant { doNow, schedule, quick, reduce }

/// Kuadran tugas (FR-P040). Penilaian tersimpan (`isImportant`, `isUrgent`)
/// dipakai bila ada; sumbu yang kosong memakai aturan turunan: penting =
/// prioritas bukan Rendah, mendesak = tenggat paling lambat besok. Tugas yang
/// belum dinilai sama sekali tetap jatuh ke aturan turunan, tanpa migrasi
/// massal (TASK-P131).
Quadrant quadrantOf(
  Task task, {
  required DayClock clock,
  required DateTime now,
}) {
  final String? due = task.dueDate;
  final String tomorrow = clock.displayDate(now.add(const Duration(days: 1)));
  final bool urgent =
      task.isUrgent ?? (due != null && due.compareTo(tomorrow) <= 0);
  final bool important =
      task.isImportant ?? (task.priority != TaskPriority.low);
  return quadrantFrom(important: important, urgent: urgent);
}

/// Prioritas level turunan dari kuadran (FR-P040a): Kerjakan sekarang =
/// Tinggi; Jadwalkan dan Delegasikan atau singkat = Sedang; Kurangi = Rendah.
/// Hanya dipanggil saat penilaian disimpan atau tugas dipindah kuadran; tidak
/// dihitung ulang saat tenggat berubah.
int priorityFromQuadrant(Quadrant q) => switch (q) {
  Quadrant.doNow => TaskPriority.high,
  Quadrant.schedule => TaskPriority.medium,
  Quadrant.quick => TaskPriority.medium,
  Quadrant.reduce => TaskPriority.low,
};

Quadrant quadrantFrom({required bool important, required bool urgent}) {
  if (important) {
    return urgent ? Quadrant.doNow : Quadrant.schedule;
  }
  return urgent ? Quadrant.quick : Quadrant.reduce;
}

/// Penilaian (penting, mendesak) yang disimpan saat tugas dipindah ke kuadran
/// [q] (FR-P040b). Kebalikan dari [quadrantFrom].
({bool important, bool urgent}) assessmentOf(Quadrant q) => switch (q) {
  Quadrant.doNow => (important: true, urgent: true),
  Quadrant.schedule => (important: true, urgent: false),
  Quadrant.quick => (important: false, urgent: true),
  Quadrant.reduce => (important: false, urgent: false),
};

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
