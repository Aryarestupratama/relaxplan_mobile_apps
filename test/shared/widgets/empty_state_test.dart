import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/shared/widgets/empty_state.dart';
import 'package:relaxplan/shared/widgets/error_alert.dart';
import 'package:relaxplan/shared/widgets/land_in.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: RbTheme.light(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('EmptyState menampilkan pesan dan memanggil aksi', (
    tester,
  ) async {
    int taps = 0;
    await tester.pumpWidget(
      _wrap(
        EmptyState(
          icon: Icons.inbox_outlined,
          title: 'Judul',
          message: 'Pesan',
          actionLabel: 'Aksi',
          onAction: () => taps++,
        ),
      ),
    );

    expect(find.text('Judul'), findsOneWidget);
    expect(find.text('Pesan'), findsOneWidget);
    await tester.tap(find.text('Aksi'));
    expect(taps, 1);
  });

  testWidgets('EmptyState tanpa aksi tidak menampilkan tombol', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const EmptyState(
          icon: Icons.inbox_outlined,
          title: 'Judul',
          message: 'Pesan',
        ),
      ),
    );

    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('ErrorAlert memanggil Coba lagi', (tester) async {
    int retries = 0;
    await tester.pumpWidget(
      _wrap(
        ErrorAlert(
          icon: Icons.cloud_off_outlined,
          message: 'Galat',
          onRetry: () => retries++,
        ),
      ),
    );

    await tester.tap(find.text('Coba lagi'));
    expect(retries, 1);
  });

  testWidgets('animateIcon: ikon mendarat; bawaan tanpa animasi', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const EmptyState(icon: Icons.search, title: 'J', message: 'P'),
      ),
    );
    expect(find.byType(LandIn), findsNothing);

    await tester.pumpWidget(
      _wrap(
        const EmptyState(
          icon: Icons.search,
          title: 'J',
          message: 'P',
          animateIcon: true,
        ),
      ),
    );
    expect(find.byType(LandIn), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.search), findsOneWidget);
  });
}
