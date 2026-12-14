import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/tasks/data/task_values.dart';
import 'package:relaxplan/features/tasks/ui/task_labels.dart';

void main() {
  const DayClock clock = DayClock(dayStartHour: 4);
  final DateTime now = DateTime(2026, 12, 6, 10);

  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  test('estimate', () {
    expect(TaskLabels.estimate(45), '45 mnt');
    expect(TaskLabels.estimate(120), '2 jam');
    expect(TaskLabels.estimate(90), '1 jam 30 mnt');
  });

  test('priority dan status', () {
    expect(TaskLabels.priority(TaskPriority.high), 'Tinggi');
    expect(TaskLabels.priority(TaskPriority.medium), 'Sedang');
    expect(TaskLabels.priority(TaskPriority.low), 'Rendah');
    expect(TaskLabels.status(TaskStatus.doing), 'Dikerjakan');
  });

  test('due: hari ini, besok, tanggal, dan jam', () {
    String due(String date, [String? time]) =>
        TaskLabels.due(dueDate: date, dueTime: time, clock: clock, now: now);
    expect(due('2026-12-06'), 'Hari ini');
    expect(due('2026-12-07'), 'Besok');
    expect(due('2026-12-09'), '9 Des');
    expect(due('2027-01-02'), '2 Jan 2027');
    expect(due('2026-12-06', '16:00'), 'Hari ini, 16.00');
  });

  test('formDate: hari lengkap tanpa tahun, tahun bila beda tahun', () {
    expect(TaskLabels.formDate('2026-12-09', now: now), 'Rabu, 9 Des');
    expect(TaskLabels.formDate('2027-01-02', now: now), 'Sabtu, 2 Jan 2027');
    expect(TaskLabels.formDate('bukan-tanggal', now: now), 'bukan-tanggal');
  });

  test('shortFormDate: hari singkat, tahun bila beda tahun', () {
    expect(TaskLabels.shortFormDate('2026-12-03', now: now), 'Kam, 3 Des');
    expect(TaskLabels.shortFormDate('2026-12-09', now: now), 'Rab, 9 Des');
    expect(TaskLabels.shortFormDate('2027-01-02', now: now), 'Sab, 2 Jan 2027');
    expect(
      TaskLabels.shortFormDate('bukan-tanggal', now: now),
      'bukan-tanggal',
    );
  });

  test('overdue: null, hitungan hari, dan hari yang sama', () {
    String? overdue(String date, [String? time]) => TaskLabels.overdue(
      dueDate: date,
      dueTime: time,
      clock: clock,
      now: now,
    );
    expect(overdue('2026-12-06'), isNull);
    expect(overdue('2026-12-05'), 'Terlambat 1 hari');
    expect(overdue('2026-12-03'), 'Terlambat 3 hari');
    expect(overdue('2026-12-06', '09:00'), 'Sudah lewat jamnya');
  });
}
