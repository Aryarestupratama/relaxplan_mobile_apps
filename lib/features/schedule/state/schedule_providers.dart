import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/schedule/state/week_model.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

/// Data Jadwal minggu untuk hari terpilih (kunci: tanggal kalender pukul
/// 00.00). Dihitung ulang saat daftar tugas berubah; semua dari data lokal
/// (FR-P019).
final weekDataProvider = Provider.family<AsyncValue<WeekData>, DateTime>(
  (ref, selected) => ref
      .watch(tasksProvider)
      .whenData((tasks) => WeekData.from(tasks: tasks, selected: selected)),
);
