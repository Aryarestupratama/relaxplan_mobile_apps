import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/router/app_routes.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/settings/ui/about_screen.dart';

Widget _app() {
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(path: '/', builder: (_, _) => const AboutScreen()),
      for (final String p in <String>[AppRoutes.terms, AppRoutes.privacy])
        GoRoute(
          path: p,
          builder: (_, _) => Scaffold(appBar: AppBar(), body: Text('layar:$p')),
        ),
    ],
  );
  return ProviderScope(
    overrides: [appVersionProvider.overrideWith((ref) async => '0.1.0')],
    child: MaterialApp.router(theme: RbTheme.light(), routerConfig: router),
  );
}

void main() {
  testWidgets('menampilkan versi, membuka Syarat dan Privasi', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Versi 0.1.0'), findsOneWidget);
    expect(find.byKey(const Key('app_logo')), findsOneWidget);

    await tester.tap(find.byKey(const Key('about_terms')));
    await tester.pumpAndSettle();
    expect(find.text('layar:${AppRoutes.terms}'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('about_privacy')));
    await tester.pumpAndSettle();
    expect(find.text('layar:${AppRoutes.privacy}'), findsOneWidget);
  });

  testWidgets('Beri nilai memberi kabar ramah', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('about_rate')));
    await tester.pump();
    expect(find.text(AppTexts.settingsSoon), findsOneWidget);
  });
}
