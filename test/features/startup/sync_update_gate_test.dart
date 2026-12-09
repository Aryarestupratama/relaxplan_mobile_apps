import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/core/db/db_providers.dart';
import 'package:relaxplan/core/sync/sync_engine.dart';
import 'package:relaxplan/core/sync/sync_providers.dart';
import 'package:relaxplan/core/sync/sync_report.dart';
import 'package:relaxplan/features/auth/data/session_profile.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/startup/state/update_gate_controller.dart';
import 'package:relaxplan/features/sync/state/sync_controller.dart';
import 'package:relaxplan/features/sync/state/sync_state.dart';

import 'fake_min_version_repository.dart';

class _VerifiedSession extends SessionController {
  @override
  SessionState build() => const SignedIn(
    SessionProfile(name: 'Uji', email: 'uji@example.test', emailVerified: true),
  );
}

class _CountingEngine implements SyncEngine {
  int runs = 0;

  @override
  Future<SyncReport> sync() async {
    runs++;
    return const SyncReport(outcome: SyncOutcome.synced);
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ProviderContainer _container(String minimum, _CountingEngine engine) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      minVersionRepositoryProvider.overrideWithValue(
        FakeMinVersionRepository(() async => minimum),
      ),
      appVersionProvider.overrideWith((ref) async => '0.1.0'),
      sessionControllerProvider.overrideWith(_VerifiedSession.new),
      syncEngineProvider.overrideWithValue(engine),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 9, 12)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('versi wajib diperbarui tidak menyinkronkan', () async {
    final _CountingEngine engine = _CountingEngine();
    final ProviderContainer c = _container('0.2.0', engine);

    final SyncReport? report = await c
        .read(syncControllerProvider.notifier)
        .request(SyncTrigger.manual);

    expect(report, isNull);
    expect(engine.runs, 0);
  });

  test('versi memenuhi tetap menyinkronkan', () async {
    final _CountingEngine engine = _CountingEngine();
    final ProviderContainer c = _container('0.0.0', engine);

    await c.read(syncControllerProvider.notifier).request(SyncTrigger.resume);

    expect(engine.runs, 1);
  });
}
