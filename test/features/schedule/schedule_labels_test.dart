import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/features/schedule/ui/schedule_labels.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  test('nama hari singkat dan judul hari', () {
    final DateTime monday = DateTime(2026, 12, 7);
    expect(ScheduleLabels.weekdayShort(monday), 'Sen');
    expect(ScheduleLabels.dayHeading(monday), 'Senin, 7 Desember');
  });

  test('rentang minggu dalam satu bulan, dua bulan, dan dua tahun', () {
    expect(
      ScheduleLabels.weekRange(DateTime(2026, 12, 7), DateTime(2026, 12, 13)),
      '7 - 13 Des 2026',
    );
    expect(
      ScheduleLabels.weekRange(DateTime(2026, 11, 30), DateTime(2026, 12, 6)),
      '30 Nov - 6 Des 2026',
    );
    expect(
      ScheduleLabels.weekRange(DateTime(2026, 12, 28), DateTime(2027, 1, 3)),
      '28 Des 2026 - 3 Jan 2027',
    );
  });

  test('label pembaca layar memuat jumlah tugas', () {
    final DateTime day = DateTime(2026, 12, 7);
    expect(
      ScheduleLabels.daySemantics(day, 0),
      'Senin, 7 Desember, Tidak ada tugas',
    );
    expect(ScheduleLabels.daySemantics(day, 3), 'Senin, 7 Desember, 3 tugas');
  });

  test('label pembaca layar menyebut bentrok bila ada', () {
    final DateTime day = DateTime(2026, 12, 7);
    expect(
      ScheduleLabels.daySemantics(day, 2, hasConflict: true),
      'Senin, 7 Desember, 2 tugas, ada bentrok',
    );
    expect(
      ScheduleLabels.daySemantics(day, 2, hasConflict: false),
      'Senin, 7 Desember, 2 tugas',
    );
  });

  test('judul bulan', () {
    expect(ScheduleLabels.monthTitle(DateTime(2026, 12, 1)), 'Desember 2026');
    expect(ScheduleLabels.monthTitle(DateTime(2027, 1, 15)), 'Januari 2027');
  });
}
