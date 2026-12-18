import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

/// Empat kuadran Eisenhower (FR-P040, Fase 4).
enum Quadrant { doNow, schedule, quick, reduce }

/// Aturan SEMENTARA untuk pratinjau UI (OQ-P104): belum ada penilaian
/// Penting dan Mendesak di data. Penting = prioritas bukan Rendah;
/// mendesak = tenggat paling lambat besok. Diganti setelah FR-nya ada.
Quadrant quadrantOf(Task task, {required DayClock clock, required DateTime now}) {
  final String? due = task.dueDate;
  final String tomorrow = clock.displayDate(now.add(const Duration(days: 1)));
  final bool urgent = due != null && due.compareTo(tomorrow) <= 0;
  final bool important = task.priority != TaskPriority.low;
  if (important) {
    return urgent ? Quadrant.doNow : Quadrant.schedule;
  }
  return urgent ? Quadrant.quick : Quadrant.reduce;
}
