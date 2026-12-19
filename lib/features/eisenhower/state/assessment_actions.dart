import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/features/eisenhower/state/quadrant.dart';
import 'package:relaxplan/features/tasks/data/task_repository.dart';
import 'package:relaxplan/features/tasks/state/task_providers.dart';

/// Memindahkan tugas antar kuadran Eisenhower (FR-P040b). Menyimpan penilaian
/// dan prioritas turunan lewat [TaskRepository.setAssessment]; tenggat tidak
/// berubah. Kegagalan menjadi `false` agar layar cukup menampilkan pesan
/// umum (RULE-P040).
class AssessmentActions {
  AssessmentActions(this._tasks);

  final TaskRepository _tasks;

  Future<bool> moveToQuadrant(String id, Quadrant quadrant) async {
    final ({bool important, bool urgent}) a = assessmentOf(quadrant);
    try {
      await _tasks.setAssessment(id, important: a.important, urgent: a.urgent);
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
