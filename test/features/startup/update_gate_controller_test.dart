import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/config/app_constants.dart';
import 'package:relaxplan/core/error/api_error_kind.dart';
import 'package:relaxplan/core/error/api_exception.dart';
import 'package:relaxplan/features/startup/state/update_gate_controller.dart';

import 'fake_min_version_repository.dart';

ProviderContainer _container(
  FakeMinVersionRepository repository, {
  String current = '0.1.0',
}) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      minVersionRepositoryProvider.overrideWithValue(repository),
      appVersionProvider.overrideWith((ref) async => current),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<String?> _offline() async =>
    throw const ApiException(kind: ApiErrorKind.offline, message: 'offline');

void main() {
  test('versi di bawah minimum memblokir', () async {
    final ProviderContainer c = _container(
      FakeMinVersionRepository(() async => '0.2.0'),
    );
    expect(await c.read(updateGateProvider.notifier).check(), isTrue);
    expect(c.read(updateGateProvider), isTrue);
  });

  test('versi memenuhi, kosong, atau tidak dikenal tidak memblokir', () async {
    for (final (String? minimum, String current) in <(String?, String)>[
      ('0.1.0', '0.1.0'),
      (null, '0.1.0'),
      ('9.0.0', AppConstants.unknownAppVersion),
    ]) {
      final ProviderContainer c = _container(
        FakeMinVersionRepository(() async => minimum),
        current: current,
      );
      expect(await c.read(updateGateProvider.notifier).check(), isFalse);
    }
  });

  test('gagal-terbuka saat offline', () async {
    final ProviderContainer c = _container(FakeMinVersionRepository(_offline));
    expect(await c.read(updateGateProvider.notifier).check(), isFalse);
  });

  testWidgets('gagal-terbuka bila server diam melewati batas waktu', (
    tester,
  ) async {
    final Completer<String?> never = Completer<String?>();
    final ProviderContainer c = _container(
      FakeMinVersionRepository(() => never.future),
    );
    bool? result;
    unawaited(
      c.read(updateGateProvider.notifier).check().then((v) => result = v),
    );

    await tester.pump(AppConstants.versionCheckTimeout);

    expect(result, isFalse);
  });

  test('pemeriksaan gagal tidak membuka blokir yang sudah ada', () async {
    final FakeMinVersionRepository repository = FakeMinVersionRepository(
      () async => '0.2.0',
    );
    final ProviderContainer c = _container(repository);
    await c.read(updateGateProvider.notifier).check();

    repository.answer = _offline;
    expect(await c.read(updateGateProvider.notifier).check(), isTrue);
  });

  test('blokir terbuka bila server menurunkan minimum', () async {
    final FakeMinVersionRepository repository = FakeMinVersionRepository(
      () async => '0.2.0',
    );
    final ProviderContainer c = _container(repository);
    await c.read(updateGateProvider.notifier).check();

    repository.answer = () async => '0.0.0';
    expect(await c.read(updateGateProvider.notifier).check(), isFalse);
  });

  test('panggilan bersamaan memakai satu permintaan', () async {
    final FakeMinVersionRepository repository = FakeMinVersionRepository(
      () async => '0.2.0',
    );
    final ProviderContainer c = _container(repository);
    final UpdateGateController gate = c.read(updateGateProvider.notifier);

    final List<bool> results = await Future.wait(<Future<bool>>[
      gate.check(),
      gate.resolve(),
    ]);

    expect(results, <bool>[true, true]);
    expect(repository.calls, 1);
  });

  test('resolve bertanya lagi hanya selama belum ada jawaban', () async {
    final FakeMinVersionRepository repository = FakeMinVersionRepository(
      _offline,
    );
    final ProviderContainer c = _container(repository);
    final UpdateGateController gate = c.read(updateGateProvider.notifier);

    await gate.resolve();
    repository.answer = () async => '0.0.0';
    await gate.resolve();
    await gate.resolve();

    expect(repository.calls, 2);
  });
}
