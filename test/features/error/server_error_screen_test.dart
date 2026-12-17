import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/error/ui/server_error_screen.dart';

Widget _app({String? code, String initial = '/error'}) {
  final GoRouter router = GoRouter(
    initialLocation: initial,
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (c, s) => Scaffold(
          body: Column(
            children: <Widget>[
              const Text('beranda'),
              TextButton(
                onPressed: () => c.push('/error'),
                child: const Text('buka galat'),
              ),
            ],
          ),
        ),
      ),
      GoRoute(
        path: '/error',
        builder: (c, s) => ServerErrorScreen(code: code),
      ),
    ],
  );
  return ProviderScope(
    child: MaterialApp.router(theme: RbTheme.light(), routerConfig: router),
  );
}

void main() {
  testWidgets('menampilkan judul, pesan, tombol, dan kode', (tester) async {
    await tester.pumpWidget(_app(code: 'ERR-502'));
    await tester.pumpAndSettle();

    expect(find.text('Ada yang belum berjalan'), findsOneWidget);
    expect(
      find.text('Bukan salahmu. Coba lagi sebentar, tugasmu aman.'),
      findsOneWidget,
    );
    expect(find.text('Coba lagi'), findsOneWidget);
    expect(find.text('Kembali ke Beranda'), findsOneWidget);
    expect(find.text('Kode: ERR-502'), findsOneWidget);
    // Catatan ilustrasi mockup tidak menjadi teks layar.
    expect(find.textContaining('Ilustrasi'), findsNothing);
  });

  testWidgets('tanpa kode: baris kode tidak tampil', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.textContaining('Kode:'), findsNothing);
  });

  testWidgets('Kembali ke Beranda menuju Beranda', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('server_error_home')));
    await tester.pumpAndSettle();
    expect(find.text('beranda'), findsOneWidget);
  });

  testWidgets('Coba lagi kembali ke layar sebelumnya', (tester) async {
    await tester.pumpWidget(_app(initial: '/'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('buka galat'));
    await tester.pumpAndSettle();
    expect(find.text('Ada yang belum berjalan'), findsOneWidget);

    await tester.tap(find.byKey(const Key('server_error_retry')));
    await tester.pumpAndSettle();
    expect(find.text('beranda'), findsOneWidget);
  });

  testWidgets('skala teks 200% tidak overflow', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: _app(code: 'ERR-502'),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
