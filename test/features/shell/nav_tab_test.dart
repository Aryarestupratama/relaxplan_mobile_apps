import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/features/shell/state/nav_tab.dart';

void main() {
  test('urutan tab mengikuti navigasi bawah', () {
    expect(NavTab.values, <NavTab>[
      NavTab.home,
      NavTab.schedule,
      NavTab.focus,
      NavTab.notes,
    ]);
  });

  test('fromPath memetakan jalur tab', () {
    expect(NavTab.fromPath(AppRoutes.home), NavTab.home);
    expect(NavTab.fromPath(AppRoutes.tasks), NavTab.schedule);
    expect(NavTab.fromPath(AppRoutes.focus), NavTab.focus);
    expect(NavTab.fromPath(AppRoutes.notes), NavTab.notes);
  });

  test('fromPath null untuk jalur di luar tab', () {
    expect(NavTab.fromPath(AppRoutes.taskDetailPath('a')), isNull);
    expect(NavTab.fromPath(AppRoutes.settings), isNull);
    expect(NavTab.fromPath(AppRoutes.search), isNull);
    expect(NavTab.fromPath(''), isNull);
  });

  test('path tiap tab sesuai rute', () {
    expect(NavTab.home.path, '/');
    expect(NavTab.schedule.path, '/tasks');
    expect(NavTab.focus.path, '/focus');
    expect(NavTab.notes.path, '/notes');
  });
}
