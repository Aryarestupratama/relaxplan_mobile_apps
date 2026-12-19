import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:relaxplan/core/theme/rb_icons.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/error/ui/server_error_screen.dart';

/// Awan di layar ini melayang tanpa henti (loop ke-3, P149), jadi
/// `pumpAndSettle` tidak pernah selesai; putar waktu dengan `pump`.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Widget _app({
  String? code,
  String initial = '/error',
  bool reduceMotion = false,
}) {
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
    child: MaterialApp.router(
      theme: RbTheme.light(),
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: child ?? const SizedBox.shrink(),
      ),
    ),
  );
}

void main() {
  testWidgets('menampilkan judul, pesan, tombol, dan kode', (tester) async {
    await tester.pumpWidget(_app(code: 'ERR-502'));
    await _settle(tester);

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
    await _settle(tester);
    expect(find.textContaining('Kode:'), findsNothing);
  });

  testWidgets('Kembali ke Beranda menuju Beranda', (tester) async {
    await tester.pumpWidget(_app());
    await _settle(tester);
    await tester.tap(find.byKey(const Key('server_error_home')));
    await _settle(tester);
    expect(find.text('beranda'), findsOneWidget);
  });

  testWidgets('Coba lagi kembali ke layar sebelumnya', (tester) async {
    await tester.pumpWidget(_app(initial: '/'));
    await _settle(tester);
    await tester.tap(find.text('buka galat'));
    await _settle(tester);
    expect(find.text('Ada yang belum berjalan'), findsOneWidget);

    await tester.tap(find.byKey(const Key('server_error_retry')));
    await _settle(tester);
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
    await _settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('awan melayang tanpa henti (loop ke-3)', (tester) async {
    await tester.pumpWidget(_app(code: 'ERR-502'));
    await _settle(tester);
    expect(find.byKey(const Key('server_error_cloud')), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);

    final Offset before = tester.getTopLeft(
      find.byIcon(RbIcons.cloudOff),
    );
    await tester.pump(const Duration(milliseconds: 800));
    expect(tester.getTopLeft(find.byIcon(RbIcons.cloudOff)), isNot(before));
  });

  testWidgets('pengurangan gerak: awan diam dan loop mati', (tester) async {
    await tester.pumpWidget(_app(reduceMotion: true));
    await tester.pumpAndSettle();
    expect(find.byIcon(RbIcons.cloudOff), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
