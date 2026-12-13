import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';

void main() {
  test('fromQuery memilih tampilan; kosong atau asing jatuh ke minggu', () {
    expect(ScheduleView.fromQuery('week'), ScheduleView.week);
    expect(ScheduleView.fromQuery('list'), ScheduleView.list);
    expect(ScheduleView.fromQuery(null), ScheduleView.week);
    expect(ScheduleView.fromQuery('month'), ScheduleView.week);
  });

  test('nilai kueri sama dengan konstanta rute', () {
    expect(ScheduleView.week.query, AppRoutes.viewWeek);
    expect(ScheduleView.list.query, AppRoutes.viewList);
  });

  test('tasksPath menyusun kueri kategori dan tampilan', () {
    expect(AppRoutes.tasksPath(), '/tasks');
    expect(AppRoutes.tasksPath(view: 'list'), '/tasks?view=list');
    expect(AppRoutes.tasksPath(categoryId: 'c1'), '/tasks?category=c1');
    expect(
      AppRoutes.tasksPath(categoryId: 'c1', view: 'list'),
      '/tasks?category=c1&view=list',
    );
  });
}
