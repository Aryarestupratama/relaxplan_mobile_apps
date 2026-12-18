import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/settings/ui/priority_method_screen.dart';

void main() {
  testWidgets('Simpan dengan Penting & mendesak membuka pratinjau Eisenhower', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final GoRouter router = GoRouter(
      routes: <RouteBase>[
        GoRoute(path: '/', builder: (_, _) => const PriorityMethodScreen()),
        GoRoute(
          path: AppRoutes.eisenhower,
          builder: (_, _) => const Scaffold(body: Text('layar:eisenhower')),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: RbTheme.light(), routerConfig: router),
    );

    expect(find.text(AppTexts.priorityMethodTitle), findsOneWidget);
    await tester.tap(find.byKey(const Key('priority_method_matrix')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('priority_method_save')));
    await tester.pumpAndSettle();

    expect(find.text('layar:eisenhower'), findsOneWidget);
  });
}
