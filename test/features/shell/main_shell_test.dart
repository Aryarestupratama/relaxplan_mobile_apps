import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:relaxplan/core/db/app_database.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/core/time/day_clock.dart';
import 'package:relaxplan/features/categories/state/category_providers.dart';
import 'package:relaxplan/features/focus/data/active_focus.dart';
import 'package:relaxplan/features/focus/data/focus_active_store.dart';
import 'package:relaxplan/features/focus/state/focus_providers.dart';
import 'package:relaxplan/features/settings/state/settings_providers.dart';
import 'package:relaxplan/features/shell/ui/main_shell.dart';

/// Penyimpanan sesi fokus kosong (tidak ada sesi berjalan).
class _NoFocusStore implements FocusActiveStore {
  @override
  ActiveFocus? read() => null;

  @override
  Future<void> write(ActiveFocus session) async {}

  @override
  Future<void> clear() async {}
}

/// Router uji dengan bentuk yang sama seperti `routerProvider`: empat rute
/// tab di dalam `ShellRoute`, rute lain di luarnya.
GoRouter _router({String initial = AppRoutes.home}) {
  Widget page(String name) =>
      Scaffold(body: Center(child: Text('layar:$name')));
  return GoRouter(
    initialLocation: initial,
    routes: <RouteBase>[
      ShellRoute(
        builder: (context, state, child) =>
            MainShell(location: state.uri.path, child: child),
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => page('home'),
          ),
          GoRoute(
            path: AppRoutes.tasks,
            builder: (context, state) => page('jadwal'),
          ),
          GoRoute(
            path: AppRoutes.focus,
            builder: (context, state) => page('fokus'),
          ),
          GoRoute(
            path: AppRoutes.notes,
            builder: (context, state) => page('catatan'),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.noteNew,
        builder: (context, state) => page('catatan-baru'),
      ),
      GoRoute(
        path: AppRoutes.taskDetail,
        builder: (context, state) =>
            page('detail:${state.pathParameters['id']}'),
      ),
    ],
  );
}

Widget _app(GoRouter router) {
  return ProviderScope(
    overrides: [
      focusActiveStoreProvider.overrideWithValue(_NoFocusStore()),
      categoriesProvider.overrideWith(
        (ref) => Stream<List<Category>>.value(const <Category>[]),
      ),
      dayClockProvider.overrideWithValue(const DayClock(dayStartHour: 4)),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 6, 10)),
    ],
    child: MaterialApp.router(
      theme: RbTheme.light(),
      locale: const Locale('id'),
      supportedLocales: const <Locale>[Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
    ),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id');
  });

  testWidgets('menampilkan bar bersama layar tab awal', (tester) async {
    await tester.pumpWidget(_app(_router()));
    await tester.pumpAndSettle();

    expect(find.text('layar:home'), findsOneWidget);
    for (final String id in <String>['home', 'schedule', 'focus', 'notes']) {
      expect(find.byKey(Key('nav_$id')), findsOneWidget);
    }
    expect(find.byKey(const Key('nav_add_button')), findsOneWidget);
  });

  testWidgets('memilih tab berpindah layar', (tester) async {
    await tester.pumpWidget(_app(_router()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav_schedule')));
    await tester.pumpAndSettle();
    expect(find.text('layar:jadwal'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_focus')));
    await tester.pumpAndSettle();
    expect(find.text('layar:fokus'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_notes')));
    await tester.pumpAndSettle();
    expect(find.text('layar:catatan'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_home')));
    await tester.pumpAndSettle();
    expect(find.text('layar:home'), findsOneWidget);
  });

  testWidgets('tab aktif mengikuti rute (dibuka langsung)', (tester) async {
    await tester.pumpWidget(_app(_router(initial: AppRoutes.notes)));
    await tester.pumpAndSettle();

    FontWeight? weight(String label) =>
        tester.widget<Text>(find.text(label)).style?.fontWeight;
    expect(weight('Catatan'), FontWeight.w700);
    expect(weight('Beranda'), isNot(FontWeight.w700));
  });

  testWidgets('tab aktif berpindah saat tab dipilih', (tester) async {
    await tester.pumpWidget(_app(_router()));
    await tester.pumpAndSettle();

    FontWeight? weight(String label) =>
        tester.widget<Text>(find.text(label)).style?.fontWeight;
    expect(weight('Beranda'), FontWeight.w700);

    await tester.tap(find.byKey(const Key('nav_schedule')));
    await tester.pumpAndSettle();

    expect(weight('Jadwal'), FontWeight.w700);
    expect(weight('Beranda'), isNot(FontWeight.w700));
  });

  testWidgets('tombol + membuka formulir Tambah tugas', (tester) async {
    await tester.pumpWidget(_app(_router()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav_add_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('task_title_field')), findsOneWidget);
    expect(find.byKey(const Key('task_save_button')), findsOneWidget);
  });

  testWidgets('di tab Catatan tombol + membuka formulir catatan baru', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_router(initial: AppRoutes.notes)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav_add_button')));
    await tester.pumpAndSettle();

    expect(find.text('layar:catatan-baru'), findsOneWidget);
  });

  testWidgets('layar di luar tab menutup bar', (tester) async {
    final GoRouter router = _router();
    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();

    unawaited(router.push(AppRoutes.taskDetailPath('a')));
    await tester.pumpAndSettle();

    expect(find.text('layar:detail:a'), findsOneWidget);
    expect(find.byKey(const Key('nav_add_button')).hitTestable(), findsNothing);
  });
}
