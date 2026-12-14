import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';
import 'package:relaxplan/features/schedule/state/view_option.dart';

void main() {
  test('Minggu dan Bulan menyorot Jadwal; Daftar menyorot Daftar', () {
    expect(ViewOption.of(ScheduleView.week), ViewOption.schedule);
    expect(ViewOption.of(ScheduleView.month), ViewOption.schedule);
    expect(ViewOption.of(ScheduleView.list), ViewOption.list);
  });

  test('Jadwal dari Daftar membuka Minggu; dari Minggu atau Bulan tetap', () {
    expect(ViewOption.schedule.resolve(ScheduleView.list), ScheduleView.week);
    expect(ViewOption.schedule.resolve(ScheduleView.week), ScheduleView.week);
    expect(ViewOption.schedule.resolve(ScheduleView.month), ScheduleView.month);
  });

  test('Daftar selalu membuka Daftar', () {
    for (final ScheduleView view in ScheduleView.values) {
      expect(ViewOption.list.resolve(view), ScheduleView.list);
    }
  });

  test('Eisenhower dan Kanban belum tersedia dan tidak punya tampilan', () {
    expect(ViewOption.eisenhower.available, isFalse);
    expect(ViewOption.kanban.available, isFalse);
    expect(ViewOption.eisenhower.resolve(ScheduleView.week), isNull);
    expect(ViewOption.kanban.resolve(ScheduleView.list), isNull);
    expect(ViewOption.list.available, isTrue);
    expect(ViewOption.schedule.available, isTrue);
  });
}
