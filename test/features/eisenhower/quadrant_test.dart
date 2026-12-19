import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/eisenhower/state/quadrant.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';

import '../tasks/task_fixtures.dart';

void main() {
  const DayClock clock = DayClock(dayStartHour: 0);
  final DateTime now = DateTime(2026, 12, 19, 10);

  group('quadrantOf', () {
    test('belum dinilai memakai aturan turunan', () {
      expect(
        quadrantOf(
          makeTask(priority: TaskPriority.high, dueDate: '2026-12-20'),
          clock: clock,
          now: now,
        ),
        Quadrant.doNow,
      );
      expect(
        quadrantOf(
          makeTask(priority: TaskPriority.high, dueDate: '2026-12-25'),
          clock: clock,
          now: now,
        ),
        Quadrant.schedule,
      );
      expect(
        quadrantOf(
          makeTask(priority: TaskPriority.low, dueDate: '2026-12-19'),
          clock: clock,
          now: now,
        ),
        Quadrant.quick,
      );
      expect(
        quadrantOf(
          makeTask(priority: TaskPriority.low),
          clock: clock,
          now: now,
        ),
        Quadrant.reduce,
      );
    });

    test('penilaian tersimpan mengalahkan prioritas dan tenggat', () {
      // Prioritas Tinggi dan tenggat besok akan menjadi Kerjakan sekarang.
      final task = makeTask(
        priority: TaskPriority.high,
        dueDate: '2026-12-20',
        isImportant: false,
        isUrgent: false,
      );
      expect(quadrantOf(task, clock: clock, now: now), Quadrant.reduce);
    });

    test('sumbu yang kosong memakai aturan turunan per sumbu', () {
      final task = makeTask(
        priority: TaskPriority.low,
        dueDate: '2026-12-20',
        isImportant: true,
      );
      // Penting dari penilaian, mendesak dari tenggat besok.
      expect(quadrantOf(task, clock: clock, now: now), Quadrant.doNow);
    });
  });

  test('priorityFromQuadrant mengikuti FR-P040a', () {
    expect(priorityFromQuadrant(Quadrant.doNow), TaskPriority.high);
    expect(priorityFromQuadrant(Quadrant.schedule), TaskPriority.medium);
    expect(priorityFromQuadrant(Quadrant.quick), TaskPriority.medium);
    expect(priorityFromQuadrant(Quadrant.reduce), TaskPriority.low);
  });

  test('assessmentOf kebalikan quadrantFrom', () {
    for (final Quadrant q in Quadrant.values) {
      final ({bool important, bool urgent}) a = assessmentOf(q);
      expect(quadrantFrom(important: a.important, urgent: a.urgent), q);
    }
  });
}
