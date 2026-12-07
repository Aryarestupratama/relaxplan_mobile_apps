import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/home/state/category_task_counts.dart';
import 'package:relaxplan/features/home/state/today_model.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

/// Data Beranda: dihitung ulang tiap daftar tugas atau jam awal hari
/// berubah. Jam sistem dibaca saat dihitung; pergantian hari tanpa
/// perubahan data baru terlihat saat layar dibangun ulang (mis. aplikasi
/// dibuka lagi).
final Provider<AsyncValue<TodayModel>> todayModelProvider =
    Provider<AsyncValue<TodayModel>>((ref) {
      final DayClock clock = ref.watch(dayClockProvider);
      final DateTime now = ref.watch(clockProvider)();
      return ref
          .watch(tasksProvider)
          .whenData(
            (tasks) => TodayModel.from(tasks, clock: clock, now: now),
          );
    });

/// Jumlah tugas belum selesai per ID kategori.
final Provider<Map<String, int>> categoryTaskCountsProvider =
    Provider<Map<String, int>>((ref) {
      final tasks = ref.watch(tasksProvider).value;
      return tasks == null
          ? const <String, int>{}
          : CategoryTaskCounts.of(tasks);
    });
