import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:relaxplan/core/api/api_providers.dart';
import 'package:relaxplan/features/auth/state/session_controller.dart';
import 'package:relaxplan/features/auth/state/session_state.dart';
import 'package:relaxplan/features/crisis/data/contact_launcher.dart';
import 'package:relaxplan/features/crisis/data/crisis_contact_list.dart';
import 'package:relaxplan/features/crisis/data/crisis_contacts_repository.dart';
import 'package:relaxplan/features/legal/state/legal_providers.dart';
import 'package:relaxplan/features/reminders/state/setup_providers.dart';

final Provider<CrisisContactsRepository> crisisContactsRepositoryProvider =
    Provider<CrisisContactsRepository>(
      (ref) => CrisisContactsRepository(
        api: ref.watch(apiClientProvider),
        preferences: ref.watch(sharedPreferencesProvider),
        loadAsset: ref.watch(assetTextLoaderProvider),
      ),
    );

/// Pembuka aplikasi telepon dan peramban. Di-override pada pengujian.
final Provider<ContactLauncher> contactLauncherProvider =
    Provider<ContactLauncher>((ref) => const AndroidContactLauncher());

/// Daftar yang ditampilkan: salinan lokal atau bawaan. Tanpa percobaan ulang
/// otomatis; galat tampil dengan tombol "Coba lagi".
final FutureProvider<CrisisContactList> crisisContactsProvider =
    FutureProvider<CrisisContactList>(
      (ref) => ref.watch(crisisContactsRepositoryProvider).readLocal(),
      retry: (retryCount, error) => null,
    );

/// Memperbarui salinan dari server. Hanya saat sudah masuk karena rutenya
/// butuh token; tamu memakai salinan atau bawaan.
final Provider<Future<void> Function()> crisisContactsRefreshProvider =
    Provider<Future<void> Function()>((ref) {
      return () async {
        if (ref.read(sessionControllerProvider) is! SignedIn) {
          return;
        }
        final bool changed = await ref
            .read(crisisContactsRepositoryProvider)
            .refresh();
        if (changed && ref.mounted) {
          ref.invalidate(crisisContactsProvider);
        }
      };
    });

/// Menyimpan salinan sejak awal (saat sesi masuk terbaca), supaya daftar
/// terbaru sudah ada ketika pengguna membutuhkannya tanpa internet.
final Provider<void> crisisContactsPrefetchProvider = Provider<void>((ref) {
  ref.listen<SessionState>(sessionControllerProvider, (previous, next) {
    if (next is SignedIn && previous is! SignedIn) {
      unawaited(ref.read(crisisContactsRefreshProvider)());
    }
  }, fireImmediately: true);
});
