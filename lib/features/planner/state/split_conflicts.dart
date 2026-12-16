import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/time/floating_time.dart';
import 'package:relaxplan/features/planner/data/split_result.dart';
import 'package:relaxplan/features/planner/state/split_controller.dart';
import 'package:relaxplan/features/planner/state/split_prefill.dart';
import 'package:relaxplan/features/planner/state/split_preview.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

/// Tugas yang sudah ada dan bertabrakan dengan satu bagian usulan.
class SplitConflict {
  const SplitConflict({required this.title, this.startTime});

  final String title;

  /// Jam mulai `HH:mm` tugas itu; `null` bila tanpa jam.
  final String? startTime;
}

/// Bentrok bagian usulan dengan blok tugas yang sudah ada (TASK-P074b,
/// FR-P022). Hanya saran, tidak pernah memblokir Terapkan (RULE-P052).
abstract final class SplitConflicts {
  /// Tanggal bagian usulan yang jamnya beririsan dengan blok tugas lain
  /// pada hari yang sama. Lihat [byDate].
  static Set<String> dates({
    required List<SplitItem> items,
    required List<Task> existing,
  }) => byDate(items: items, existing: existing).keys.toSet();

  /// Tugas pertama yang bentrok untuk tiap tanggal bagian usulan. Bagian
  /// tanpa jam dilewati. Tugas selesai tidak dihitung; blok yang hanya
  /// bersentuhan tidak bentrok. Blok lama tanpa jam selesai sah dianggap
  /// berlangsung [AppConstants.defaultBlockMinutes] (OQ-P42), seperti di
  /// Jadwal.
  static Map<String, SplitConflict> byDate({
    required List<SplitItem> items,
    required List<Task> existing,
  }) {
    final Map<String, SplitConflict> result = <String, SplitConflict>{};
    for (final SplitItem item in items) {
      final ({int start, int end})? span = _span(
        item.startTime,
        item.endTime,
      );
      if (span == null) {
        continue;
      }
      for (final Task task in existing) {
        if (task.dueDate != item.date || task.status == TaskStatus.done) {
          continue;
        }
        final ({int start, int end})? other = _span(
          task.startTime,
          task.endTime,
        );
        if (other != null && span.start < other.end && other.start < span.end) {
          result[item.date] = SplitConflict(
            title: task.title,
            startTime: task.startTime,
          );
          break;
        }
      }
    }
    return result;
  }

  static ({int start, int end})? _span(String? start, String? end) {
    final ({int hour, int minute})? from = FloatingTime.parseTime(start);
    if (from == null) {
      return null;
    }
    final int startMinutes = from.hour * 60 + from.minute;
    final ({int hour, int minute})? to = FloatingTime.parseTime(end);
    final int endMinutes = to == null ? 0 : to.hour * 60 + to.minute;
    return (
      start: startMinutes,
      end: endMinutes > startMinutes
          ? endMinutes
          : startMinutes + AppConstants.defaultBlockMinutes,
    );
  }
}

/// Tugas yang bentrok untuk tiap tanggal bagian pratinjau; kosong bila
/// belum ada pratinjau atau usulan tanpa jam.
final splitConflictsProvider = Provider.autoDispose
    .family<Map<String, SplitConflict>, SplitPrefill>((
      ref,
      SplitPrefill prefill,
    ) {
      final SplitPreview? preview = ref.watch(
        splitControllerProvider(prefill).select((s) => s.preview),
      );
      if (preview == null) {
        return const <String, SplitConflict>{};
      }
      final List<Task> tasks = ref.watch(tasksProvider).value ?? const <Task>[];
      return SplitConflicts.byDate(items: preview.items, existing: tasks);
    });

/// Tanggal bagian pratinjau yang bentrok dengan tugas yang ada; kosong bila
/// belum ada pratinjau atau usulan tanpa jam.
final splitConflictDatesProvider = Provider.autoDispose
    .family<Set<String>, SplitPrefill>((ref, SplitPrefill prefill) {
      return ref.watch(splitConflictsProvider(prefill)).keys.toSet();
    });
