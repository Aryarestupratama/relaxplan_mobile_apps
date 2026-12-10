import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relaxplan/core/sync/sync_providers.dart';
import 'package:relaxplan/core/texts/app_texts.dart';
import 'package:relaxplan/core/theme/rb_theme.dart';
import 'package:relaxplan/features/sync/state/sync_controller.dart';
import 'package:relaxplan/features/sync/state/sync_display.dart';
import 'package:relaxplan/features/sync/state/sync_state.dart';
import 'package:relaxplan/features/sync/ui/offline_banner.dart';
import 'package:relaxplan/features/sync/ui/sync_status_chip.dart';

/// Pengganti [SyncController] dengan status yang bisa diubah tes.
class _FakeSync extends SyncController {
  _FakeSync(this._initial);

  final SyncStatus _initial;

  @override
  SyncState build() => SyncState(status: _initial);

  void setStatus(SyncStatus status) => state = SyncState(status: status);
}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: RbTheme.light(),
    home: Scaffold(body: child),
  );
}

void main() {
  group('syncDisplayOf', () {
    test('offline menang atas antrean', () {
      expect(syncDisplayOf(SyncStatus.offline, 0), SyncDisplay.offline);
      expect(syncDisplayOf(SyncStatus.offline, 3), SyncDisplay.offline);
    });

    test('antrean berisi atau status pending dan failed: menunggu', () {
      expect(syncDisplayOf(SyncStatus.synced, 2), SyncDisplay.pending);
      expect(syncDisplayOf(SyncStatus.pending, 0), SyncDisplay.pending);
      expect(syncDisplayOf(SyncStatus.failed, 0), SyncDisplay.pending);
    });

    test('tersinkron dan antrean kosong: tersimpan', () {
      expect(syncDisplayOf(SyncStatus.synced, 0), SyncDisplay.saved);
    });
  });

  group('banner offline', () {
    ProviderContainer container(_FakeSync fake) {
      final ProviderContainer c = ProviderContainer(
        overrides: [
          syncControllerProvider.overrideWith(() => fake),
          pendingMutationCountProvider.overrideWith(
            (ref) => Stream<int>.value(0),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('tampil saat offline, hilang setelah ditutup', () {
      final _FakeSync fake = _FakeSync(SyncStatus.offline);
      final ProviderContainer c = container(fake);
      final ProviderSubscription<bool> sub = c.listen<bool>(
        offlineBannerVisibleProvider,
        (_, _) {},
      );
      addTearDown(sub.close);

      expect(c.read(offlineBannerVisibleProvider), isTrue);
      c.read(offlineBannerDismissedProvider.notifier).dismiss();
      expect(c.read(offlineBannerVisibleProvider), isFalse);
    });

    test('tampil lagi setelah sempat online lalu offline kembali', () {
      final _FakeSync fake = _FakeSync(SyncStatus.offline);
      final ProviderContainer c = container(fake);
      final ProviderSubscription<bool> sub = c.listen<bool>(
        offlineBannerVisibleProvider,
        (_, _) {},
      );
      addTearDown(sub.close);

      c.read(offlineBannerDismissedProvider.notifier).dismiss();
      expect(c.read(offlineBannerVisibleProvider), isFalse);

      fake.setStatus(SyncStatus.synced);
      expect(c.read(offlineBannerVisibleProvider), isFalse);

      fake.setStatus(SyncStatus.offline);
      expect(c.read(offlineBannerVisibleProvider), isTrue);
    });

    test('tidak tampil saat status bukan offline', () {
      for (final SyncStatus status in <SyncStatus>[
        SyncStatus.synced,
        SyncStatus.pending,
        SyncStatus.failed,
      ]) {
        final ProviderContainer c = container(_FakeSync(status));
        expect(c.read(offlineBannerVisibleProvider), isFalse);
      }
    });
  });

  group('SyncStatusChip', () {
    testWidgets('teks dan label TalkBack per keadaan', (tester) async {
      final Map<SyncDisplay, String> labels = <SyncDisplay, String>{
        SyncDisplay.saved: AppTexts.syncChipSaved,
        SyncDisplay.pending: AppTexts.syncChipPending,
        SyncDisplay.offline: AppTexts.syncChipOffline,
      };
      for (final MapEntry<SyncDisplay, String> entry in labels.entries) {
        await tester.pumpWidget(_wrap(SyncStatusChip(display: entry.key)));
        expect(find.text(entry.value), findsOneWidget);
        expect(
          find.bySemanticsLabel(AppTexts.syncChipSemantics(entry.value)),
          findsOneWidget,
        );
      }
    });
  });

  group('OfflineBanner', () {
    testWidgets('pesan dan Mengerti', (tester) async {
      int dismissed = 0;
      await tester.pumpWidget(
        _wrap(OfflineBanner(onDismiss: () => dismissed++)),
      );

      expect(find.text(AppTexts.offlineBannerMessage), findsOneWidget);
      await tester.tap(find.text(AppTexts.offlineBannerAction));
      expect(dismissed, 1);
      expect(
        tester.getSize(find.byKey(const Key('offline_banner_dismiss'))).height,
        greaterThanOrEqualTo(48),
      );
    });
  });
}
