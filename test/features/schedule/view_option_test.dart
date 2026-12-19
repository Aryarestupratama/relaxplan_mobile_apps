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

  test('Semua pilihan tersedia; Eisenhower dan Kanban layar sendiri', () {
    for (final ViewOption option in ViewOption.values) {
      expect(option.available, isTrue);
    }
    expect(ViewOption.eisenhower.resolve(ScheduleView.week), isNull);
    expect(ViewOption.kanban.resolve(ScheduleView.list), isNull);
  });

  test('pilihan Tampilan Jadwal tanpa Daftar; nilai default_view', () {
    expect(ViewOption.defaultChoices, <ViewOption>[
      ViewOption.schedule,
      ViewOption.eisenhower,
      ViewOption.kanban,
    ]);
    expect(ViewOption.schedule.defaultViewValue, 'schedule');
    expect(ViewOption.eisenhower.defaultViewValue, 'matrix');
    expect(ViewOption.kanban.defaultViewValue, 'kanban');
    expect(ViewOption.list.defaultViewValue, isNull);
  });

  test('fromDefaultView: list, kosong, dan asing menjadi Jadwal', () {
    expect(ViewOption.fromDefaultView('matrix'), ViewOption.eisenhower);
    expect(ViewOption.fromDefaultView('kanban'), ViewOption.kanban);
    expect(ViewOption.fromDefaultView('schedule'), ViewOption.schedule);
    expect(ViewOption.fromDefaultView('list'), ViewOption.schedule);
    expect(ViewOption.fromDefaultView(null), ViewOption.schedule);
  });
}
