import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/time/sleep_window.dart';
import 'package:relaxplan/features/schedule/state/month_model.dart';
import 'package:relaxplan/features/schedule/state/week_model.dart';
import 'package:relaxplan/features/sleep/state/sleep_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

/// Data Jadwal minggu untuk hari terpilih (kunci: tanggal kalender pukul
/// 00.00). Dihitung ulang saat daftar tugas atau jam tidur berubah; semua
/// dari data lokal (FR-P019). Blok yang melewati jam tidur ditandai
/// (FR-P022).
final weekDataProvider = Provider.family<AsyncValue<WeekData>, DateTime>((
  ref,
  selected,
) {
  final SleepWindow? sleep = ref.watch(sleepWindowProvider);
  return ref
      .watch(tasksProvider)
      .whenData(
        (tasks) =>
            WeekData.from(tasks: tasks, selected: selected, sleep: sleep),
      );
});

/// Data Jadwal bulan untuk bulan yang memuat hari terpilih (kunci: tanggal
/// kalender pukul 00.00). Sama seperti [weekDataProvider]: dari data lokal.
final monthDataProvider = Provider.family<AsyncValue<MonthData>, DateTime>((
  ref,
  selected,
) {
  final SleepWindow? sleep = ref.watch(sleepWindowProvider);
  return ref
      .watch(tasksProvider)
      .whenData(
        (tasks) =>
            MonthData.from(tasks: tasks, selected: selected, sleep: sleep),
      );
});
