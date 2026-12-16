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

/// Bentrok bagian usulan dengan blok tugas yang sudah ada (TASK-P074b,
/// FR-P022). Hanya saran, tidak pernah memblokir Terapkan (RULE-P052).
abstract final class SplitConflicts {
  /// Tanggal bagian usulan yang jamnya beririsan dengan blok tugas lain
  /// pada hari yang sama. Bagian tanpa jam dilewati. Tugas selesai tidak
  /// dihitung; blok yang hanya bersentuhan tidak bentrok. Blok lama tanpa
  /// jam selesai sah dianggap berlangsung
  /// [AppConstants.defaultBlockMinutes] (OQ-P42), seperti di Jadwal.
  static Set<String> dates({
    required List<SplitItem> items,
    required List<Task> existing,
  }) {
    final Set<String> result = <String>{};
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
          result.add(item.date);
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

/// Tanggal bagian pratinjau yang bentrok dengan tugas yang ada; kosong bila
/// belum ada pratinjau atau usulan tanpa jam.
final splitConflictDatesProvider = Provider.autoDispose
    .family<Set<String>, SplitPrefill>((ref, SplitPrefill prefill) {
      final SplitPreview? preview = ref.watch(
        splitControllerProvider(prefill).select((s) => s.preview),
      );
      if (preview == null) {
        return const <String>{};
      }
      final List<Task> tasks = ref.watch(tasksProvider).value ?? const <Task>[];
      return SplitConflicts.dates(items: preview.items, existing: tasks);
    });
