import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/eisenhower/state/quadrant.dart';
import 'package:relaxplan/features/tasks/data/task_repository.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

/// Menyimpan penilaian tugas: pindah kuadran (FR-P040b) dan penilaian dari
/// formulir tugas (FR-P040a). Menyimpan penilaian
/// dan prioritas turunan lewat [TaskRepository.setAssessment]; tenggat tidak
/// berubah. Kegagalan menjadi `false` agar layar cukup menampilkan pesan
/// umum (RULE-P040).
class AssessmentActions {
  AssessmentActions(this._tasks);

  final TaskRepository _tasks;

  Future<bool> moveToQuadrant(String id, Quadrant quadrant) {
    final ({bool important, bool urgent}) a = assessmentOf(quadrant);
    return setAssessment(id, important: a.important, urgent: a.urgent);
  }

  /// Menyimpan penilaian dari formulir tugas (TASK-P105).
  Future<bool> setAssessment(
    String id, {
    required bool important,
    required bool urgent,
  }) async {
    try {
      await _tasks.setAssessment(id, important: important, urgent: urgent);
      return true;
    } on Object {
      return false;
    }
  }
}

final Provider<AssessmentActions> assessmentActionsProvider =
    Provider<AssessmentActions>(
      (ref) => AssessmentActions(ref.watch(taskRepositoryProvider)),
    );
