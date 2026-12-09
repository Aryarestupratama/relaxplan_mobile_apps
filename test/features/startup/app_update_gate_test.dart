import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/startup/state/update_gate_controller.dart';
import 'package:relaxplan/features/startup/ui/app_update_gate.dart';

import 'fake_min_version_repository.dart';

const String _content = 'isi aplikasi';

Future<void> _pump(
  WidgetTester tester,
  FakeMinVersionRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        minVersionRepositoryProvider.overrideWithValue(repository),
        appVersionProvider.overrideWith((ref) async => '0.1.0'),
      ],
      child: MaterialApp(
        theme: RbTheme.light(),
        builder: (context, child) =>
            AppUpdateGate(child: child ?? const SizedBox.shrink()),
        home: const Scaffold(body: Text(_content)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('versi memenuhi menampilkan aplikasi', (tester) async {
    await _pump(tester, FakeMinVersionRepository(() async => '0.0.0'));

    expect(find.text(_content), findsOneWidget);
    expect(find.text(AppTexts.updateTitle), findsNothing);
  });

  testWidgets('versi lama menutup aplikasi, Cek lagi dapat membukanya', (
    tester,
  ) async {
    final FakeMinVersionRepository repository = FakeMinVersionRepository(
      () async => '0.2.0',
    );
    await _pump(tester, repository);

    expect(find.text(AppTexts.updateTitle), findsOneWidget);
    expect(find.text(_content), findsNothing);

    await tester.tap(find.byKey(const Key('update_check_again')));
    await tester.pumpAndSettle();
    expect(find.text(AppTexts.updateStillRequired), findsOneWidget);

    repository.answer = () async => '0.1.0';
    await tester.tap(find.byKey(const Key('update_check_again')));
    await tester.pumpAndSettle();
    expect(find.text(_content), findsOneWidget);
  });

  testWidgets('kembali ke depan memeriksa ulang', (tester) async {
    final FakeMinVersionRepository repository = FakeMinVersionRepository(
      () async => '0.0.0',
    );
    await _pump(tester, repository);

    repository.answer = () async => '0.2.0';
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text(AppTexts.updateTitle), findsOneWidget);
    expect(repository.calls, 2);
  });
}
