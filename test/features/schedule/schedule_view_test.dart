import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/features/schedule/state/schedule_view.dart';

void main() {
  test('fromQuery memilih tampilan; kosong atau asing jatuh ke minggu', () {
    expect(ScheduleView.fromQuery('week'), ScheduleView.week);
    expect(ScheduleView.fromQuery('month'), ScheduleView.month);
    expect(ScheduleView.fromQuery('list'), ScheduleView.list);
    expect(ScheduleView.fromQuery(null), ScheduleView.week);
    expect(ScheduleView.fromQuery('year'), ScheduleView.week);
  });

  test('nilai kueri sama dengan konstanta rute', () {
    expect(ScheduleView.week.query, AppRoutes.viewWeek);
    expect(ScheduleView.month.query, AppRoutes.viewMonth);
    expect(ScheduleView.list.query, AppRoutes.viewList);
  });

  test('fromQueryOrNull: kosong null, selain itu sama dengan fromQuery', () {
    expect(ScheduleView.fromQueryOrNull(null), isNull);
    expect(ScheduleView.fromQueryOrNull('month'), ScheduleView.month);
    expect(ScheduleView.fromQueryOrNull('asing'), ScheduleView.week);
  });

  test('tasksPath menyusun kueri kategori dan tampilan', () {
    expect(AppRoutes.tasksPath(), '/tasks');
    expect(AppRoutes.tasksPath(view: 'list'), '/tasks?view=list');
    expect(AppRoutes.tasksPath(view: 'month'), '/tasks?view=month');
    expect(AppRoutes.tasksPath(categoryId: 'c1'), '/tasks?category=c1');
    expect(
      AppRoutes.tasksPath(categoryId: 'c1', view: 'list'),
      '/tasks?category=c1&view=list',
    );
  });
}
